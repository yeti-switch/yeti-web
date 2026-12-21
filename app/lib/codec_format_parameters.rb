# frozen_string_literal: true

# Format parameters (SDP a=fmtp) of a codec group's codecs, checked for the
# codecs whose parameters SEMS reads. Codecs without rules accept anything,
# as before.
#
#   CodecFormatParameters.errors('AMR/8000', 'octet-align=1; mode-set=0,2,4,7') # => []
#
# Other codecs register their own rules with CodecFormatParameters.register.
module CodecFormatParameters
  RULES = {} # rubocop:disable Style/MutableConstant

  module_function

  def register(codec_name, &block)
    RULES[codec_name.downcase] = block
  end

  # => [] or a list of messages
  def errors(codec_name, value)
    return [] if codec_name.nil? || value.blank?

    rule = RULES[codec_name.downcase]
    rule ? rule.call(parse(value)) : []
  end

  # 'a=1; b = 2;c' => [['a', '1'], ['b', '2'], ['c', nil]]
  def parse(value)
    value.split(';').map(&:strip).reject(&:empty?).map do |token|
      name, val = token.split('=', 2).map(&:strip)
      [name.downcase, val]
    end
  end

  # RFC 4867 8.1 / 8.3.1, and what the SEMS AMR plug-in supports
  def amr_errors(params, max_mode)
    errs = []
    seen = {}
    params.each do |name, val|
      errs << "#{name} is given twice" if seen[name]
      seen[name] = true
      case name
      when 'octet-align', 'mode-change-neighbor'
        errs << "#{name} must be 0 or 1" unless %w[0 1].include?(val)
      when 'mode-change-period', 'mode-change-capability'
        errs << "#{name} must be 1 or 2" unless %w[1 2].include?(val)
      when 'mode-set'
        modes = val.to_s.split(',').map(&:strip)
        if modes.empty? || modes.any? { |m| !m.match?(/\A\d+\z/) || m.to_i > max_mode }
          errs << "mode-set must list modes 0-#{max_mode}"
        end
      when 'max-red'
        errs << 'max-red must be 0-65535 (ms)' unless val.to_s.match?(/\A\d+\z/) && val.to_i <= 65_535
      when 'ptime', 'maxptime'
        errs << "#{name} must be a number of ms" unless val.to_s.match?(/\A\d+\z/)
      when 'crc', 'robust-sorting', 'interleaving'
        errs << "#{name} is not supported by SEMS" unless val == '0'
      when 'channels'
        # RFC 4867 4.3.1: up to 6; SEMS puts it in a=rtpmap of its offers
        errs << 'channels must be 1-6' unless val.to_s.match?(/\A[1-6]\z/)
      end
    end
    errs
  end

  register('AMR/8000') { |params| amr_errors(params, 7) }
  register('AMR-WB/16000') { |params| amr_errors(params, 8) }
  register('EVS/16000') { |params| EvsFormatParameters.errors(params) }
end
