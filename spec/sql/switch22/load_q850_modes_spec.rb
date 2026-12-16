# frozen_string_literal: true

RSpec.describe 'switch22.load_q850_modes' do
  subject do
    SqlCaller::Yeti.select_all(sql).map(&:deep_symbolize_keys)
  end

  let(:sql) do
    'SELECT * FROM switch22.load_q850_modes()'
  end

  let!(:policy_inherit) { create(:disconnect_policy) }
  let!(:policy_disabled) { create(:disconnect_policy, q850_mode_id: System::Q850::MODE_DISABLED) }
  let!(:policy_generate) { create(:disconnect_policy, q850_mode_id: System::Q850::MODE_GENERATE) }

  before { GuiConfig.instance.update!(q850_mode_id: System::Q850::MODE_RELAY) }

  it 'responds with global mode and modes of policies that override it' do
    expect(subject).to eq(
      [
        { o_policy_id: 0, o_q850_mode_id: System::Q850::MODE_RELAY },
        { o_policy_id: policy_disabled.id, o_q850_mode_id: System::Q850::MODE_DISABLED },
        { o_policy_id: policy_generate.id, o_q850_mode_id: System::Q850::MODE_GENERATE }
      ]
    )
  end
end
