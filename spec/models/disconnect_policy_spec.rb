# frozen_string_literal: true

# == Schema Information
#
# Table name: disconnect_policy
# Database name: primary
#
#  id   :integer(4)       not null, primary key
#  name :string
#
# Unique Constraints
#
#  disconnect_code_policy_name_key  (name)
#
RSpec.describe DisconnectPolicy do
  describe '#destroy' do
    subject { disconnect_policy.destroy }

    let!(:disconnect_policy) { FactoryBot.create(:disconnect_policy) }

    shared_examples :refuses_to_destroy do |error|
      let!(:policy_code) { FactoryBot.create(:disconnect_policy_code, policy: disconnect_policy) }

      it 'keeps policy and its codes' do
        expect(subject).to eq(false)
        expect(disconnect_policy.errors[:base]).to contain_exactly(error)
        expect(described_class).to be_exists(disconnect_policy.id)
        expect(DisconnectPolicyCode).to be_exists(policy_code.id)
      end
    end

    it 'destroys policy without references' do
      expect(subject).to be_truthy
      expect(described_class).not_to be_exists(disconnect_policy.id)
    end

    context 'when policy has codes' do
      let!(:policy_codes) do
        DisconnectCode.limit(2).map { |code| FactoryBot.create(:disconnect_policy_code, policy: disconnect_policy, code:) }
      end
      let!(:another_policy_code) { FactoryBot.create(:disconnect_policy_code, policy: FactoryBot.create(:disconnect_policy)) }

      it 'destroys policy with its own codes only' do
        expect(subject).to be_truthy
        expect(described_class).not_to be_exists(disconnect_policy.id)
        expect(DisconnectPolicyCode.where(id: policy_codes.map(&:id))).to be_empty
        expect(DisconnectPolicyCode).to be_exists(another_policy_code.id)
      end
    end

    context 'when policy is used as gateway orig_disconnect_policy' do
      before { FactoryBot.create(:gateway, orig_disconnect_policy: disconnect_policy) }

      include_examples :refuses_to_destroy, 'Cannot delete record because dependent gateways exist'
    end

    context 'when policy is used as gateway term_disconnect_policy' do
      before { FactoryBot.create(:gateway, term_disconnect_policy: disconnect_policy) }

      include_examples :refuses_to_destroy, 'Cannot delete record because dependent term gateways exist'
    end
  end
end
