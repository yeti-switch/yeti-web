# frozen_string_literal: true

RSpec.describe 'Report Realtime Termination Distribution', type: :feature do
  include_context :login_as_admin
  include_context :clean_cdr_db

  let(:index_page) { ActiveAdminPages::RealtimeTerminationDistributionsIndexPage.new }

  describe 'index' do
    context 'when valid data' do
      let!(:vendor) { FactoryBot.create(:vendor) }
      let!(:second_vendor) { FactoryBot.create(:vendor) }

      before do
        FactoryBot.create_list(:cdr, 5, vendor: vendor)
        FactoryBot.create(:cdr, vendor: second_vendor)
        visit report_realtime_termination_distributions_path(q: { time_interval_eq: 1.day })
      end

      it 'should render index page properly' do
        expect(index_page).to have_page_title(text: 'Report Realtime Termination Distributions')
        expect(index_page.table).to have_rows(count: 2)
        expect(index_page.table).to have_row_with(:vendor, vendor.display_name)
        expect(index_page.table).to have_row_with(:vendor, second_vendor.display_name)
        expect(page).to have_select 'Time Interval', selected: '1 Day'
        expect(index_page.flashes).to have_no_flash(:warning)
        expect(index_page.flashes).to have_no_flash(:error)
      end
    end
  end
end
