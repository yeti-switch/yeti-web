# frozen_string_literal: true

RSpec.describe 'numberlist item imports', 'filter' do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::NumberlistItemImportsIndexPage.new }

  subject { click_button :Filter }

  context 'by REJECT action' do
    let!(:record) { FactoryBot.create(:importing_numberlist_item, action_id: Routing::NumberlistItem::ACTION_REJECT) }

    before do
      FactoryBot.create(:importing_numberlist_item, action_id: Routing::NumberlistItem::ACTION_ACCEPT)
      visit numberlist_item_imports_path
      index_page.filters.filter(:action_id_eq).select_option(Routing::NumberlistItem::ACTIONS.fetch(Routing::NumberlistItem::ACTION_REJECT))
    end

    it 'should render filtered records only', :js do
      subject

      expect(page).to have_field_tom_select('ACTION', with: Routing::NumberlistItem::ACTIONS.fetch(Routing::NumberlistItem::ACTION_REJECT))
      expect(index_page.table).to have_rows count: 1
      expect(index_page.table).to have_row_with :id, record.id.to_s
      expect(index_page.table).to have_row_with :action, Routing::NumberlistItem::ACTIONS.fetch(Routing::NumberlistItem::ACTION_REJECT)
    end
  end
end
