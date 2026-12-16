# frozen_string_literal: true

RSpec.describe 'switch22.load_q850_codes' do
  subject do
    SqlCaller::Yeti.select_all(sql).map(&:deep_symbolize_keys)
  end

  let(:sql) do
    'SELECT * FROM switch22.load_q850_codes()'
  end

  let!(:sip_code) { create(:disconnect_code, :sip, code: 486, q850_cause: 34, q850_text: 'busy here') }
  let!(:ts_code) { create(:disconnect_code, :ts, code: 480, q850_cause: 41) }
  let!(:code_without_cause) { create(:disconnect_code, :ts, code: 503) }

  it 'responds with codes that have a Q.850 cause' do
    expect(subject).to include(
      { o_id: sip_code.id, o_namespace_id: DisconnectCode::NS_SIP, o_code: 486, o_q850_cause: 34, o_q850_text: 'busy here' },
      { o_id: ts_code.id, o_namespace_id: DisconnectCode::NS_TS, o_code: 480, o_q850_cause: 41, o_q850_text: nil }
    )
    expect(subject.pluck(:o_id)).not_to include(code_without_cause.id)
    expect(subject.pluck(:o_q850_cause)).to all(be_present)
  end

  it 'includes default causes of internal codes' do
    expect(subject).to include(a_hash_including(o_id: DisconnectCode::DC_NO_ROUTES, o_q850_cause: 3))
  end
end
