# frozen_string_literal: true

# format_parameters of a CodecGroupCodec, by the rules of its codec
# (CodecFormatParameters).
class CodecFormatParametersValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    CodecFormatParameters.errors(record.codec&.name, value).each do |msg|
      record.errors.add attribute, msg
    end
  end
end
