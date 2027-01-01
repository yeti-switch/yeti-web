# frozen_string_literal: true

# Checks an array of SIP URI parameters, each one `name` or `name=value` (RFC 3261, uri-parameters).
# SEMS puts them into the header as is, so a separator inside an item would add another parameter
# or break the header.
class SipUriParamsValidator < ActiveModel::EachValidator
  PARAM_CHARS = %r{(?:[a-zA-Z0-9\-_.!~*'()\[\]/:&+$]|%\h{2})+}
  PARAM_FORMAT = /\A#{PARAM_CHARS}(?:=#{PARAM_CHARS})?\z/

  def validate_each(record, attribute, values)
    raw_values = Array.wrap(record.read_attribute_before_type_cast(attribute))
    if raw_values.any? { |value| !value.nil? && !value.is_a?(String) }
      record.errors.add(attribute, 'must contain only strings')
      return
    end

    values.each do |value|
      if value.nil?
        record.errors.add(attribute, 'must not contain NULL')
      elsif value.include?(';')
        record.errors.add(attribute, "must not contain ;, put each parameter on its own line: #{value}")
      elsif !PARAM_FORMAT.match?(value)
        record.errors.add(attribute, "must be name or name=value without spaces and special characters: #{value}")
      end
    end

    duplicated_names(values).each do |name|
      record.errors.add(attribute, "must not contain the same parameter more than once: #{name}")
    end

    forbidden_names_used(values).each do |name|
      record.errors.add(attribute, "must not contain parameter #{name}")
    end
  end

  private

  def forbidden_names_used(values)
    forbidden = Array.wrap(options[:forbidden_names]).map { |name| name.to_s.downcase }
    return [] if forbidden.empty?

    values.compact.map { |value| value[/\A[^=]*/].downcase }.uniq & forbidden
  end

  # Names are case insensitive (RFC 3261, 19.1.4).
  def duplicated_names(values)
    values.compact.map { |value| value[/\A[^=]*/].downcase }.tally.select { |_, count| count > 1 }.keys
  end
end
