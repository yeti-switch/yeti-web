# frozen_string_literal: true

module ActiveAdmin
  module Inputs
    # Dynamic filters for Report::CdrFilters attribute, see app/assets/javascripts/cdr_filters.js
    class CdrFiltersInput
      include Formtastic::Inputs::Base

      def to_html
        input_wrapping do
          label_html << template.tag.div(
            class: 'cdr-filters',
            data: {
              name: "#{object_name}[#{method}]",
              fields: template.cdr_filters_fields,
              operators: template.cdr_filters_operator_labels,
              conditions: template.cdr_filters_conditions(object.public_send(method))
            }
          )
        end
      end

      def label_html_options
        super.merge(for: nil)
      end
    end
  end
end
