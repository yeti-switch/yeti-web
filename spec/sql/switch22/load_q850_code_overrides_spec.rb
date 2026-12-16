# frozen_string_literal: true

RSpec.describe 'switch22.load_q850_code_overrides' do
  subject do
    SqlCaller::Yeti.select_all(sql).map(&:deep_symbolize_keys)
  end

  let(:sql) do
    'SELECT * FROM switch22.load_q850_code_overrides()'
  end

  let!(:dpp) { create(:disconnect_policy) }
  let(:sip_code) { create(:disconnect_code, :sip, code: 486) }
  let(:ts_code) { create(:disconnect_code, :ts, code: 480) }
  let!(:sip_override) { create(:disconnect_policy_code, policy: dpp, code: sip_code, q850_cause: 17, q850_text: 'busy') }
  let!(:ts_override) { create(:disconnect_policy_code, policy: dpp, code: ts_code, q850_cause: 34) }
  let!(:override_without_cause) { create(:disconnect_policy_code, policy: dpp, code: DisconnectCode.find(DisconnectCode::DC_NO_ROUTES)) }

  it 'responds with policy codes that have a Q.850 cause' do
    expect(subject).to eq(
      [
        {
          o_policy_id: dpp.id, o_id: sip_code.id, o_namespace_id: DisconnectCode::NS_SIP, o_code: 486,
          o_q850_cause: 17, o_q850_text: 'busy'
        },
        {
          o_policy_id: dpp.id, o_id: ts_code.id, o_namespace_id: DisconnectCode::NS_TS, o_code: 480,
          o_q850_cause: 34, o_q850_text: nil
        }
      ]
    )
  end
end
