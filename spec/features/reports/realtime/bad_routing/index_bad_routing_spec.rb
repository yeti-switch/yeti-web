# frozen_string_literal: true

RSpec.describe 'Report Realtime Bad Routing' do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::RealtimeBadRoutingsIndexPage.new }

  describe 'index' do
    context 'when valid data' do
      let!(:bad_routing) { FactoryBot.create(:bad_routing) }
      let!(:second_bad_routing) { FactoryBot.create(:bad_routing) }

      before { visit report_realtime_bad_routings_path }

      it 'should render index page properly' do
        expect(index_page).to have_page_title(text: 'Report Realtime Bad Routings')
        expect(index_page.table).to have_rows(count: 2)
        expect(index_page.table).to have_row_with(:customer_auth, bad_routing.customer_auth.display_name)
        expect(index_page.table).to have_row_with(:customer_auth, second_bad_routing.customer_auth.display_name)
        expect(index_page.flashes).to have_flash(:notice_message, 'Records for time interval 60 seconds are displayed by default')
      end
    end
  end
end
