// Dynamic CDR filters shown as chips, see ActiveAdmin::Inputs::CdrFiltersInput.
// Each chip keeps its condition in hidden inputs: <name>[<field>_<operator>]
(function () {
    var ARRAY_OPERATORS = ['in', 'not_in']
    var SELECT_KINDS = ['reference', 'enum', 'tags']
    var FORMATS = {
        integer: /^-?\d{1,18}$/,
        decimal: /^-?\d{1,18}(\.\d{1,18})?$/,
        inet: /^[\da-f.:]+(\/\d{1,3})?$/i
    }

    function element(tag, className, text) {
        var el = $('<' + tag + '>').addClass(className)
        if (text !== undefined) el.text(text)
        return el
    }

    function button(className, text) {
        return element('button', className, text).attr('type', 'button')
    }

    function CdrFilters(root) {
        this.root = $(root)
        this.name = this.root.data('name')
        this.fields = this.root.data('fields')
        this.labels = this.root.data('operators')
        this.field = null

        this.addButton = button('cdr-filters-add', '+ Add filter')
        this.panel = element('div', 'cdr-filters-panel').hide()
        this.search = $('<input type="text" class="cdr-filters-search" placeholder="Search field">')
        this.list = element('div', 'cdr-filters-fields')
        this.editor = element('div', 'cdr-filters-editor').hide()
        this.panel.append(element('div', 'cdr-filters-menu').append(this.search, this.list), this.editor)
        this.root.append(element('div', 'cdr-filters-add-wrapper').append(this.addButton, this.panel))

        this.renderFields()
        this.root.data('conditions').forEach(this.addChip, this)
        this.bind()
    }

    CdrFilters.prototype.bind = function () {
        var self = this

        this.addButton.on('click', function () {
            self.panel.is(':visible') ? self.close() : self.open()
        })
        this.search.on('input', function () {
            var query = $(this).val().trim().toLowerCase()
            self.list.children().each(function () {
                $(this).toggle($(this).text().toLowerCase().includes(query))
            })
        })
        this.list.on('click', 'button', function () {
            self.edit({field: $(this).data('field')})
        })
        this.root.on('click', '.cdr-filter-chip-remove', function () {
            $(this).closest('.cdr-filter-chip').remove()
        })
        this.root.on('click', '.cdr-filter-chip-body', function () {
            var chip = $(this).closest('.cdr-filter-chip')
            self.open()
            self.edit(chip.data('condition'), chip)
        })
        // Enter inside of the panel must not submit the report form
        this.panel.on('keydown', function (e) {
            if (e.key === 'Escape') self.close()
            if (e.key !== 'Enter' || $(e.target).is('button')) return

            e.preventDefault()
            if ($(e.target).is(self.search)) {
                self.list.children(':visible').first().trigger('click')
            } else if ($(e.target).is('.cdr-filters-value')) {
                self.apply()
            }
        })
        // A filter that was filled but not applied must not be lost
        this.root.closest('form').on('submit', function (e) {
            if (self.field && self.hasValue() && !self.apply()) {
                e.preventDefault()
                e.stopImmediatePropagation()
            }
        })
        $(document).on('mousedown', function (e) {
            if (!self.field && !self.root[0].contains(e.target)) self.close()
        })
    }

    CdrFilters.prototype.renderFields = function () {
        this.fields.forEach(function (field) {
            this.list.append(button('cdr-filters-field', field.label).data('field', field.name))
        }, this)
    }

    CdrFilters.prototype.open = function () {
        this.close()
        this.panel.css('display', 'flex')
        this.search.trigger('focus')
    }

    CdrFilters.prototype.close = function () {
        this.field = null
        this.editedChip = null
        this.editor.hide().empty()
        this.search.val('').trigger('input')
        this.list.children().removeClass('selected')
        this.panel.hide()
    }

    CdrFilters.prototype.findField = function (name) {
        return this.fields.find(function (field) { return field.name === name })
    }

    CdrFilters.prototype.edit = function (condition, chip) {
        var self = this
        var field = this.findField(condition.field)
        this.field = field
        this.editedChip = chip

        this.list.children().each(function () {
            $(this).toggleClass('selected', $(this).data('field') === field.name)
        })

        this.operator = element('select', 'cdr-filters-operator')
        field.operators.forEach(function (operator) {
            self.operator.append(new Option(self.labels[operator], operator))
            if (operator === 'null') self.operator.append(new Option(self.labels.not_null, 'not_null'))
        })
        if (condition.operator) this.operator.val(this.displayOperator(condition))

        this.valueBlock = element('div', 'cdr-filters-value-block').append(this.buildValue(field, condition))
        this.error = element('p', 'cdr-filters-error').hide()
        this.editor.empty().append(
            element('div', 'cdr-filters-title', field.label),
            this.operator,
            this.valueBlock,
            this.error,
            element('div', 'cdr-filters-actions').append(
                button('cdr-filters-apply', 'Apply filter').on('click', function () { self.apply() }),
                button('cdr-filters-cancel', 'Cancel').on('click', function () { self.close() })
            )
        ).show()

        this.operator.on('change', function () { self.toggleValue() })
        this.toggleValue()
        initTomSelect(this.valueBlock)
        this.valueBlock.find('input.cdr-filters-value').trigger('focus')
    }

    CdrFilters.prototype.buildValue = function (field, condition) {
        var hasValue = condition.value !== undefined && condition.operator !== 'null'

        if (SELECT_KINDS.includes(field.kind)) {
            var values = hasValue ? [].concat(condition.value).map(String) : []
            var select = $('<select multiple>').addClass('cdr-filters-value')
            var options = field.options || values.map(function (value, index) {
                return {value: value, text: (condition.texts || [])[index] || value}
            })
            select.addClass(field.path ? 'tom-select-ajax' : 'tom-select')
            if (field.path) select.attr('data-path', field.path)
            options.forEach(function (option) {
                var selected = values.includes(option.value)
                select.append(new Option(option.text, option.value, selected, selected))
            })
            return select
        }

        if (field.kind === 'boolean') {
            var booleanSelect = element('select', 'cdr-filters-value')
            booleanSelect.append(new Option('Yes', 'true'), new Option('No', 'false'))
            return hasValue ? booleanSelect.val(String(condition.value)) : booleanSelect
        }

        var input = $('<input type="text" class="cdr-filters-value">')
        return hasValue ? input.val([].concat(condition.value).join(', ')) : input
    }

    CdrFilters.prototype.toggleValue = function () {
        var operator = this.operator.val()
        this.valueBlock.toggle(!['null', 'not_null'].includes(operator))
        this.valueBlock.find('input.cdr-filters-value')
            .attr('placeholder', ARRAY_OPERATORS.includes(operator) ? 'Comma separated values' : this.field.label)
    }

    CdrFilters.prototype.displayOperator = function (condition) {
        return condition.operator === 'null' && String(condition.value) === 'false' ? 'not_null' : condition.operator
    }

    CdrFilters.prototype.hasValue = function () {
        if (['null', 'not_null'].includes(this.operator.val())) return true

        var value = this.valueBlock.find('select.cdr-filters-value, input.cdr-filters-value').val()
        return Array.isArray(value) ? value.length > 0 : value.trim() !== ''
    }

    // @return [Object,null] condition, null when value is invalid
    CdrFilters.prototype.readCondition = function () {
        var operator = this.operator.val()
        var kind = this.field.kind
        if (operator === 'null' || operator === 'not_null') {
            return {field: this.field.name, operator: 'null', value: String(operator === 'null')}
        }
        if (!this.hasValue()) return null

        var control = this.valueBlock.find('select.cdr-filters-value, input.cdr-filters-value')
        if (SELECT_KINDS.includes(kind)) {
            var tomSelect = control[0].tomselect
            var values = [].concat(tomSelect.getValue())
            var texts = values.map(function (value) { return tomSelect.options[value].text })
            return {field: this.field.name, operator: operator, value: values, texts: texts, text: texts.join(', ')}
        }

        var value = control.val().trim()
        if (kind === 'boolean') {
            return {field: this.field.name, operator: operator, value: value, text: value === 'true' ? 'Yes' : 'No'}
        }

        var isArray = ARRAY_OPERATORS.includes(operator)
        var items = isArray ? value.split(',').map(function (v) { return v.trim() }).filter(Boolean) : [value]
        var valid = items.length > 0 && items.every(function (v) { return !FORMATS[kind] || FORMATS[kind].test(v) })
        if (!valid) return null

        return {field: this.field.name, operator: operator, value: isArray ? items : value, text: items.join(', ')}
    }

    CdrFilters.prototype.apply = function () {
        var condition = this.readCondition()
        if (!condition) {
            this.error.text('Value is invalid').show()
            return false
        }

        if (this.editedChip) this.editedChip.remove()
        this.addChip(condition)
        this.close()
        return true
    }

    CdrFilters.prototype.addChip = function (condition) {
        var key = condition.field + '_' + condition.operator
        var inputName = this.name + '[' + key + ']'
        var chip = element('span', 'cdr-filter-chip').attr('data-key', key).data('condition', condition)
        var body = element('span', 'cdr-filter-chip-body').append(
            element('span', 'cdr-filter-chip-field', this.findField(condition.field).label), ' ',
            element('span', 'cdr-filter-chip-operator', this.labels[this.displayOperator(condition)])
        )
        if (condition.operator !== 'null') {
            body.append(' ', element('span', 'cdr-filter-chip-value', condition.text))
        }
        chip.append(body, button('cdr-filter-chip-remove', '\u00d7').attr('title', 'Remove filter'))

        if (Array.isArray(condition.value)) {
            condition.value.forEach(function (value) {
                chip.append($('<input type="hidden">').attr('name', inputName + '[]').val(value))
            })
        } else {
            chip.append($('<input type="hidden">').attr('name', inputName).val(String(condition.value)))
        }

        this.root.children('.cdr-filter-chip').filter(function () { return $(this).data('key') === key }).remove()
        this.root.children('.cdr-filters-add-wrapper').before(chip)
    }

    $(document).ready(function () {
        $('.cdr-filters').each(function () { new CdrFilters(this) })
    })
})()
