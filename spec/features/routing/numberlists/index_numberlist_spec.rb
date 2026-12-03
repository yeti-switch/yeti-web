# frozen_string_literal: true

RSpec.describe 'Index Numberlists', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    numberlists = create_list(:numberlist, 2, :filled)
    visit numberlists_path
    index_page = ActiveAdminPages::NumberlistsIndexPage.new
    numberlists.each do |numberlist|
      expect(index_page.table.row(numberlist.id)).to have_cell(:id, exact_text: numberlist.id.to_s)
    end
  end
end
