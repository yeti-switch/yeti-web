# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.disconnect_code
# Database name: primary
#
#  id                        :integer(4)       not null, primary key
#  code                      :integer(4)       not null
#  pass_reason_to_originator :boolean          default(FALSE), not null
#  q850_cause                :integer(2)
#  q850_text                 :string
#  reason                    :string           not null
#  rewrited_code             :integer(4)
#  rewrited_reason           :string
#  silently_drop             :boolean          default(FALSE), not null
#  stop_hunting              :boolean          default(TRUE), not null
#  store_cdr                 :boolean          default(TRUE), not null
#  success                   :boolean          default(FALSE), not null
#  successnozerolen          :boolean          default(FALSE), not null
#  namespace_id              :integer(4)       not null
#
# Indexes
#
#  disconnect_code_code_success_successnozerolen_idx  (code,success,successnozerolen)
#
# Foreign Keys
#
#  disconnect_code_namespace_id_fkey  (namespace_id => disconnect_code_namespace.id)
#
RSpec.describe DisconnectCode, type: :model do
  it do
    is_expected.to validate_numericality_of(:q850_cause).only_integer
                                                        .is_greater_than_or_equal_to(1)
                                                        .is_less_than_or_equal_to(127)
                                                        .allow_nil
  end

  describe '#update' do
    subject { disconnect_code.update!(q850_cause: 34, q850_text: 'no circuit') }

    let(:disconnect_code) { described_class.find(described_class::DC_NO_ROUTES) }

    include_examples :increments_system_state, 'translations'
  end

  describe '#q850_cause_name' do
    it 'returns the cause name' do
      expect(described_class.new(q850_cause: 17).q850_cause_name).to eq System::Q850::CAUSES[17]
    end

    it 'returns nil without a cause' do
      expect(described_class.new.q850_cause_name).to be_nil
    end
  end
end
