# frozen_string_literal: true

RSpec.describe 'Index Numberlist Item', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    numberlist_items = create_list(:numberlist_item, 2, :filled)
    visit routing_numberlist_items_path
    index_page = ActiveAdminPages::NumberlistItemsIndexPage.new
    numberlist_items.each do |numberlist_item|
      row = index_page.table.row(numberlist_item.id)
      expect(row).to have_cell(:id, exact_text: numberlist_item.id.to_s)
      expect(row).to have_cell(:action, exact_text: Routing::NumberlistItem::ACTIONS.fetch(numberlist_item.action_id))
    end
  end
end
