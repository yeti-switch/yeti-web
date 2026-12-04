# frozen_string_literal: true

RSpec.describe 'Index Disconnect policy codes', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::DisconnectPolicyCodesIndexPage.new }

  it 'n+1 checks' do
    disconnect_policy_codes = create_list(:disconnect_policy_code, 2)
    visit disconnect_policy_codes_path
    disconnect_policy_codes.each do |dpc|
      expect(index_page.table.row(dpc.id)).to have_cell(:id, exact_text: dpc.id.to_s)
    end
  end
end
