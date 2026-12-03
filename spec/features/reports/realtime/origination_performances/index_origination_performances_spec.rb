# frozen_string_literal: true

RSpec.describe 'Report Realtime Origination Performance', type: :feature do
  include_context :login_as_admin
  include_context :clean_cdr_db

  let(:index_page) { ActiveAdminPages::RealtimeOriginationPerformancesIndexPage.new }

  describe 'index' do
    context 'when valid data' do
      let!(:customers_auth) { FactoryBot.create(:customers_auth) }
      let!(:second_customers_auth) { FactoryBot.create(:customers_auth) }

      before do
        FactoryBot.create_list(:cdr, 5, customer_auth: customers_auth, time_start: 28.hours.ago.utc)
        FactoryBot.create(:cdr, customer_auth: second_customers_auth, time_start: 28.hours.ago.utc)
        visit report_realtime_origination_performances_path(q: { time_interval_eq: 1.day })
      end

      it 'should render index page properly' do
        expect(index_page).to have_page_title(text: 'Report Realtime Origination Performances')
        expect(index_page.table).to have_rows(count: 2)
        expect(index_page.table).to have_row_with(:customer_auth, customers_auth.display_name)
        expect(index_page.table).to have_row_with(:customer_auth, second_customers_auth.display_name)
        expect(page).to have_select 'Time Interval', selected: '1 Day'
        expect(index_page.flashes).to have_no_flash(:warning)
        expect(index_page.flashes).to have_no_flash(:error)
      end
    end
  end
end
