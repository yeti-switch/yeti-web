# frozen_string_literal: true

RSpec.describe 'Index Disconnect policies', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::DisconnectPoliciesIndexPage.new }

  it 'n+1 checks' do
    disconnect_policies = create_list(:disconnect_policy, 2, :filled)
    visit disconnect_policies_path
    disconnect_policies.each do |disconnect_policy|
      expect(index_page.table.row(disconnect_policy.id)).to have_cell(:id, exact_text: disconnect_policy.id.to_s)
    end
  end
end
