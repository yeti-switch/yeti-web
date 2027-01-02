# frozen_string_literal: true

module CdrFiltersHelper
  # Field definitions for app/assets/javascripts/cdr_filters.js
  def cdr_filters_fields
    Report::CdrFilters::FIELDS.map do |field, kind|
      {
        name: field,
        label: cdr_filter_label(field),
        kind: kind,
        operators: Report::CdrFilters::OPERATORS.fetch(kind),
        path: Report::CdrFilters::REFERENCES.dig(field, :path),
        options: Report::CdrFilters::ENUMS[field]&.call&.map { |id, name| { value: id.to_s, text: name } }
      }.compact
    end
  end

  # Conditions that are already set, for app/assets/javascripts/cdr_filters.js
  def cdr_filters_conditions(filters)
    return [] if filters.nil?

    names = cdr_filters_names([filters])
    filters.conditions.map do |condition|
      {
        field: condition.field,
        operator: condition.operator,
        value: condition.value,
        text: cdr_filter_value(condition, names),
        texts: Array.wrap(condition.value).map { |value| names.dig(condition.field, value.to_s) || value.to_s }
      }
    end
  end

  # @param record [Report::CustomCdr, Report::IntervalCdr, Report::CustomCdrScheduler, Report::IntervalCdrScheduler]
  # @param collection [Enumerable] records of the page, names for all of them are loaded at once.
  def cdr_report_filters(record, collection = [record])
    # TODO: remove together with filters_old column
    if record.outdated_filters?
      return safe_join([tag.code(record.filters_old), tag.div('outdated, not applied to new reports', class: 'cdr-filters-outdated')])
    end

    @cdr_report_filters_names ||= cdr_filters_names(collection.map(&:filters))
    chips = record.filters.conditions.map do |condition|
      text = cdr_filter_value(condition, @cdr_report_filters_names)
      tag.span(class: 'cdr-filter-chip') do
        safe_join([
          tag.span(cdr_filter_label(condition.field), class: 'cdr-filter-chip-field'),
          tag.span(cdr_filter_operator(condition), class: 'cdr-filter-chip-operator'),
          (tag.span(text, class: 'cdr-filter-chip-value') if text)
        ].compact, ' ')
      end
    end
    tag.div(safe_join(chips, ' '), class: 'cdr-filters-list') if chips.any?
  end

  def cdr_filters_operator_labels
    I18n.t('cdr_filters.operators')
  end

  private

  def cdr_filter_label(field)
    I18n.t(field, scope: 'cdr_filters.fields', default: field.to_s.humanize)
  end

  def cdr_filter_operator(condition)
    return cdr_filters_operator_labels.fetch(condition.operator) if condition.operator != :null

    cdr_filters_operator_labels.fetch(ActiveModel::Type::Boolean.new.cast(condition.value) ? :null : :not_null)
  end

  # @return [String,nil] nil for operators without value
  def cdr_filter_value(condition, names)
    return if condition.operator == :null

    if Report::CdrFilters::FIELDS[condition.field] == :boolean
      return ActiveModel::Type::Boolean.new.cast(condition.value) ? 'Yes' : 'No'
    end

    field_names = names[condition.field] || {}
    Array.wrap(condition.value).map { |value| field_names.fetch(value.to_s, value) }.join(', ')
  end

  # @return [Hash<Symbol, Hash<String, String>>] field => id => name
  def cdr_filters_names(filters_list)
    values = Hash.new { |hash, key| hash[key] = [] }
    filters_list.compact.flat_map(&:conditions).each do |condition|
      values[condition.field].concat(Array.wrap(condition.value).map(&:to_s)) if condition.operator != :null
    end

    values.to_h do |field, ids|
      reference = Report::CdrFilters::REFERENCES[field]
      if reference
        records = reference[:class_name].constantize.where(id: ids.uniq)
        [field, records.to_h { |record| [record.id.to_s, record.display_name] }]
      else
        [field, Report::CdrFilters::ENUMS[field]&.call.to_h.transform_keys(&:to_s)]
      end
    end
  end
end
