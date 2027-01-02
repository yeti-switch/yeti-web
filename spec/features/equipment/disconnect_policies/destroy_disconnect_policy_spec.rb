# frozen_string_literal: true

RSpec.describe 'Destroy Disconnect Policy', type: :feature, js: true do
  include_context :login_as_admin

  subject do
    visit disconnect_policy_path(disconnect_policy)
    accept_confirm { click_link 'Delete Disconnect Policy' }
  end

  let(:index_page) { ActiveAdminPages::DisconnectPoliciesIndexPage.new }
  let!(:disconnect_policy) { FactoryBot.create(:disconnect_policy) }
  let!(:policy_code) { FactoryBot.create(:disconnect_policy_code, policy: disconnect_policy) }

  it 'destroys policy with its codes' do
    subject
    expect(index_page.flashes).to have_flash(:notice, 'Disconnect policy was successfully destroyed.')
    expect(DisconnectPolicy).not_to be_exists(disconnect_policy.id)
    expect(DisconnectPolicyCode).not_to be_exists(policy_code.id)
  end

  context 'when policy is used by gateway' do
    before { FactoryBot.create(:gateway, term_disconnect_policy: disconnect_policy) }

    it 'keeps policy and shows the reason' do
      subject
      expect(index_page.flashes).to have_flash(:alert, 'Disconnect policy could not be removed. Cannot delete record because dependent term gateways exist.')
      expect(DisconnectPolicy).to be_exists(disconnect_policy.id)
      expect(DisconnectPolicyCode).to be_exists(policy_code.id)
    end
  end
end
