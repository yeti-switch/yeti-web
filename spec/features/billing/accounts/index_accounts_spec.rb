# frozen_string_literal: true

RSpec.describe 'Index Accounts', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    accounts = create_list(:account, 2, :filled)
    visit accounts_path
    index = ActiveAdminPages::AccountsIndexPage.new
    accounts.each do |account|
      expect(index.table.row(account.id)).to have_cell(:id, exact_text: account.id.to_s)
    end
  end
end
