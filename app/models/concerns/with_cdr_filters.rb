# frozen_string_literal: true

module WithCdrFilters
  extend ActiveSupport::Concern

  included do
    json_attribute :filters, class_name: 'Report::CdrFilters'
    validate :validate_filters
  end

  def filters=(value)
    super(value.nil? ? {} : value)
  end

  # TODO: remove together with filters_old column
  # filters_old is a raw SQL condition created before filters were introduced, it is never executed.
  def outdated_filters?
    filters_old.present? && filters.blank?
  end

  private

  def validate_filters
    if filters.nil?
      errors.add(:filters, :invalid)
    elsif filters.invalid?
      filters.errors.full_messages.each { |message| errors.add(:filters, message) }
    end
  end
end
