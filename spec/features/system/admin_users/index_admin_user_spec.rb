# frozen_string_literal: true

RSpec.describe 'Index Admin Users', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::AdminUsersIndexPage.new }

  it 'n+1 checks' do
    admin_users = create_list(:admin_user, 2, :filled)
    visit admin_users_path
    admin_users.each do |admin_user|
      expect(index_page.table.row(admin_user.id)).to have_cell(:id, exact_text: admin_user.id.to_s)
    end
  end
end
