# frozen_string_literal: true

RSpec.describe 'Rate Management Pricelist Show' do
  include_context :login_as_admin

  context 'when valid data' do
    let!(:record) { FactoryBot.create(:rate_management_pricelist, :with_project) }

    let(:show_page) { ActiveAdminPages::PricelistsShowPage.new }

    before { visit rate_management_pricelist_path(record) }

    it 'should render show page properly' do
      expect(page).to have_http_status :ok
      expect(show_page).to have_page_title(text: record.display_name)
      expect(page).to have_selector(:active_admin_sidebar, 'History')
      expect(show_page).to have_action_item('History')
    end
  end
end
