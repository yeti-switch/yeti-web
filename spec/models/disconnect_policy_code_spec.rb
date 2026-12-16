# frozen_string_literal: true

# == Schema Information
#
# Table name: disconnect_policy_code
# Database name: primary
#
#  id                        :integer(4)       not null, primary key
#  pass_reason_to_originator :boolean          default(FALSE), not null
#  q850_cause                :integer(2)
#  q850_text                 :string
#  rewrited_code             :integer(4)
#  rewrited_reason           :string
#  stop_hunting              :boolean          default(TRUE), not null
#  code_id                   :integer(4)       not null
#  policy_id                 :integer(4)       not null
#
# Foreign Keys
#
#  disconnect_code_policy_codes_code_id_fkey    (code_id => disconnect_code.id)
#  disconnect_code_policy_codes_policy_id_fkey  (policy_id => disconnect_policy.id)
#
RSpec.describe DisconnectPolicyCode, type: :model do
  it do
    is_expected.to validate_numericality_of(:q850_cause).only_integer
                                                        .is_greater_than_or_equal_to(1)
                                                        .is_less_than_or_equal_to(127)
                                                        .allow_nil
  end

  describe '.create' do
    subject { create(:disconnect_policy_code, q850_cause: 17) }

    include_examples :increments_system_state, 'translations'
  end
end
