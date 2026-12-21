# frozen_string_literal: true

# Format parameters of an EVS codec group entry, checked against 3GPP TS
# 26.445 A.3.1 (names and values) and A.3.3.1 / Table A.6 (consistency), so
# that a typo does not reach the SDP SEMS sends. Registered with
# CodecFormatParameters for EVS/16000.
module EvsFormatParameters
  RATES = %w[5.9 7.2 8 9.6 13.2 16.4 24.4 32 48 64 96 128].freeze
  BANDWIDTHS = %w[nb wb swb fb].freeze
  BW_RANGES = %w[nb wb swb fb nb-wb nb-swb nb-fb].freeze
  # Table A.6: lowest and highest rate index per bandwidth
  RATE_BW = { 'nb' => 0..6, 'wb' => 0..11, 'swb' => 3..11, 'fb' => 5..11 }.freeze

  module_function

  # params: [[name, value], ...] (CodecFormatParameters.parse); returns a list
  # of error messages (empty: valid)
  def errors(params)
    errs = []
    seen = {}
    params.each do |key, value|
      value = value.to_s
      errs << "#{key} given twice" if seen.key?(key)
      seen[key] = value
      msg = check(key, value)
      errs << msg if msg
    end
    errs.concat(consistency(seen)) if errs.empty?
    errs
  end

  def rate_range(value)
    lo, hi = value.split('-', 2)
    lo_i = RATES.index(lo)
    return nil if lo_i.nil?
    return [lo_i, lo_i] if hi.nil?

    hi_i = RATES.index(hi)
    return nil if hi_i.nil? || hi_i <= lo_i

    [lo_i, hi_i]
  end

  def bw_range(value)
    lo, hi = value.downcase.split('-', 2)
    lo_i = BANDWIDTHS.index(lo)
    return [lo_i, lo_i] if hi.nil? && lo_i

    hi_i = BANDWIDTHS.index(hi)
    [lo_i, hi_i] if lo_i && hi_i
  end

  def check(key, value)
    case key
    when 'evs-mode-switch', 'hf-only', 'dtx', 'dtx-recv'
      "#{key} must be 0 or 1" unless %w[0 1].include?(value)
    when 'cmr'
      'cmr must be -1, 0 or 1' unless %w[-1 0 1].include?(value)
    when 'max-red'
      'max-red must be a number of milliseconds' unless value.to_s.match?(/\A\d+\z/)
    when 'br', 'br-send', 'br-recv'
      "#{key} must be a bit rate or a range of two (#{RATES.join(', ')}), e.g. 13.2-24.4" unless rate_range(value)
    when 'bw', 'bw-send', 'bw-recv'
      "#{key} must be one of #{BW_RANGES.join(', ')}" unless BW_RANGES.include?(value.downcase)
    when 'ch-send', 'ch-recv', 'channels'
      # TS 26.445 A.2.5: SEMS mixes the channels it receives and sends its audio
      # in each; channels=<n> goes into a=rtpmap of the offers
      "#{key} must be 1-6" unless value.to_s.match?(/\A[1-6]\z/)
    when 'ch-aw-recv'
      'ch-aw-recv must be -1, 0, 2, 3, 5 or 7' unless %w[-1 0 2 3 5 7].include?(value)
    when 'mode-set'
      'mode-set must be a list of AMR-WB modes 0..8, e.g. 0,2,4,7' unless value.to_s.match?(/\A[0-8](,[0-8])*\z/)
    when 'mode-change-period'
      'mode-change-period must be 1 or 2' unless %w[1 2].include?(value)
    when 'mode-change-capability'
      'mode-change-capability must be 2 for EVS' unless value == '2'
    when 'mode-change-neighbor'
      'mode-change-neighbor must be 0 or 1' unless %w[0 1].include?(value)
    when 'ptime', 'maxptime'
      "#{key} belongs in a=#{key} (the codec group's ptime), not in the format parameters"
    else
      "unknown EVS parameter #{key} (TS 26.445 A.3.1)"
    end
  end

  def consistency(p)
    errs = []
    %w[br bw].each do |k|
      next unless p[k]

      %W[#{k}-send #{k}-recv].each do |d|
        errs << "#{d} must equal #{k} when both are given" if p[d] && !p[d].casecmp?(p[k])
      end
    end
    errs << 'dtx-recv must equal dtx when both are given' if p['dtx'] && p['dtx-recv'] && p['dtx'] != p['dtx-recv']
    [%w[br bw], %w[br-send bw-send], %w[br-recv bw-recv]].each do |rk, wk|
      r = p[rk] || p['br']
      w = p[wk] || p['bw']
      next unless r && w

      rl, rh = rate_range(r)
      wl, wh = bw_range(w)
      ok = (wl..wh).any? { |b| (rl..rh).any? { |i| RATE_BW[BANDWIDTHS[b]].cover?(i) } }
      errs << "no bit rate in #{r} is allowed with bandwidth #{w} (TS 26.445 Table A.6)" unless ok
    end
    errs.uniq
  end
end
