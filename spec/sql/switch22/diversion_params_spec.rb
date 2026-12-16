# frozen_string_literal: true

RSpec.describe 'switch22.diversion_params' do
  subject do
    SqlCaller::Yeti.select_value(
      'SELECT switch22.diversion_params(?::varchar[], ?::smallint, ?::varchar)',
      received.nil? ? nil : PG::TextEncoder::Array.new.encode(received),
      mode_id,
      params
    )
  end

  let(:received) { %w[reason=user-busy counter=1] }
  let(:params) { 'reason=unconditional;screen=no' }

  shared_examples :returns do |expected|
    it "returns #{expected.inspect}" do
      value = subject.is_a?(String) ? PG::TextDecoder::Array.new.decode(subject) : subject
      expect(value).to eq(expected)
    end
  end

  context 'as received' do
    let(:mode_id) { Gateway::DIVERSION_PARAMS_MODE_AS_RECEIVED }

    include_examples :returns, %w[reason=user-busy counter=1]
  end

  context 'add missing' do
    let(:mode_id) { Gateway::DIVERSION_PARAMS_MODE_ADD_MISSING }

    include_examples :returns, %w[reason=user-busy counter=1 screen=no]

    context 'without received parameters' do
      let(:received) { nil }

      include_examples :returns, %w[reason=unconditional screen=no]
    end

    context 'parameter names are case insensitive, blanks are skipped' do
      let(:params) { ' Reason=unconditional;; privacy=off ' }

      include_examples :returns, %w[reason=user-busy counter=1 privacy=off]
    end
  end

  context 'override' do
    let(:mode_id) { Gateway::DIVERSION_PARAMS_MODE_OVERRIDE }

    include_examples :returns, %w[counter=1 reason=unconditional screen=no]
  end

  context 'replace all' do
    let(:mode_id) { Gateway::DIVERSION_PARAMS_MODE_REPLACE }

    include_examples :returns, %w[reason=unconditional screen=no]

    context 'without configured parameters' do
      let(:params) { nil }

      include_examples :returns, []
    end
  end
end
