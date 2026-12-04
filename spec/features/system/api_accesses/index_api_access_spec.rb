# frozen_string_literal: true

RSpec.describe 'Index Api Accesses', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::ApiAccessesIndexPage.new }

  it 'n+1 checks' do
    api_accesss = create_list(:api_access, 2)
    visit customer_portal_logins_path
    api_accesss.each do |api_access|
      expect(index_page.table.row(api_access.id)).to have_cell(:id, exact_text: api_access.id.to_s)
    end
  end
end
