# frozen_string_literal: true

RSpec.describe 'Report Realtime Not Authenticated' do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::RealtimeNotAuthenticatedsIndexPage.new }

  describe 'index' do
    context 'when valid data' do
      let!(:not_authenticated_cdr) { FactoryBot.create(:not_authenticated) }
      let!(:second_not_authenticated_cdr) { FactoryBot.create(:not_authenticated) }

      before { visit report_realtime_not_authenticateds_path }

      it 'should render index page properly' do
        expect(index_page).to have_page_title(text: 'Report Realtime Not Authenticateds')
        expect(index_page.table).to have_rows(count: 2)
        expect(index_page.table).to have_row_with(:auth_orig_ip, not_authenticated_cdr.auth_orig_ip)
        expect(index_page.table).to have_row_with(:auth_orig_ip, second_not_authenticated_cdr.auth_orig_ip)
        expect(page).to have_select 'Time Interval', selected: '1 Minute'
        expect(index_page.flashes).to have_flash(:notice_message, 'Records for time interval 60 seconds are displayed by default')
      end
    end
  end
end
