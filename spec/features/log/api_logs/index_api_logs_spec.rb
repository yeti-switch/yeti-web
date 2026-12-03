# frozen_string_literal: true

RSpec.describe 'Index Log Api Logs', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::ApiLogsIndexPage.new }

  before { Log::ApiLog.destroy_all }

  context 'when visit index page with two API Logs' do
    let!(:api_log_first) { FactoryBot.create(:api_log, request_id: SecureRandom.uuid) }
    let!(:api_log_second) { FactoryBot.create(:api_log, request_id: SecureRandom.uuid) }

    before { visit api_logs_path }

    it 'should render index page properly' do
      expect(index_page.table).to have_rows count: 2
      expect(index_page.table.row(api_log_first.id)).to have_cell(:id, exact_text: api_log_first.id.to_s)
      expect(index_page.table.row(api_log_second.id)).to have_cell(:id, exact_text: api_log_second.id.to_s)
      expect(index_page.table.row(api_log_first.id)).to have_cell(:request_id, exact_text: api_log_first.request_id)
      expect(index_page.table.row(api_log_second.id)).to have_cell(:request_id, exact_text: api_log_second.request_id)
      expect(index_page.table.row(api_log_first.id)).to have_cell(:tags, exact_text: '')
      expect(page).not_to have_link 'CSV'
    end
  end

  describe 'filter' do
    subject { click_button :Filter }

    let(:record_attrs) { {} }
    let!(:record) { FactoryBot.create(:api_log, record_attrs) }

    describe 'by Remote IP' do
      context 'when valid data' do
        let(:record_attrs) { super().merge remote_ip: '127.0.0.1' }

        before do
          visit api_logs_path
          fill_in 'Remote IP', with: '127.0.0.1'
        end

        it 'should render filtered records only' do
          subject

          expect(index_page.table).to have_rows count: 1
          expect(index_page.table.row(record.id)).to have_cell(:id, exact_text: record.id.to_s)
          expect(page).to have_field 'Remote IP', with: '127.0.0.1'
        end
      end
    end

    describe 'by Controller', :js do
      let(:record_attrs) { super().merge controller: 'Api::Rest::Admin::AuthController' }

      before do
        visit api_logs_path
        fill_in_tom_select 'CONTROLLER', with: 'Api::Rest::Admin::AuthController'
      end

      it 'should return filtered records only' do
        subject

        expect(index_page.table).to have_rows count: 1
        expect(index_page.table.row(record.id)).to have_cell(:id, exact_text: record.id.to_s)
      end
    end

    describe 'by "Tag Equals"' do
      context 'when filter by tag1' do
        let(:record_attrs) { super().merge tags: %w[tag1 tag2] }

        before do
          FactoryBot.create(:api_log, tags: %w[tag5])
          allow(YetiConfig).to receive(:api_log_tags).and_return(%w[tag1 tag2])
          visit api_logs_path
          fill_in 'Tag Equals', with: 'tag1'
        end

        it 'should render filtered records only' do
          subject

          expect(index_page.table).to have_rows count: 1
          expect(index_page.table.row(record.id)).to have_cell(:id, exact_text: record.id.to_s)
        end
      end

      context 'when there is NO any "api_log_tags" configuration' do
        before do
          allow(YetiConfig).to receive(:api_log_tags).and_return(nil)
          visit api_logs_path
        end

        it 'should render index page properly' do
          expect(index_page).to have_page_title(text: 'Api Logs')
        end
      end
    end
  end
end
