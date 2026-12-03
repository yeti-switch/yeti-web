# frozen_string_literal: true

RSpec.describe 'Show Log Api Logs' do
  include_context :login_as_admin

  let(:show_page) { ActiveAdminPages::ApiLogsShowPage.new }
  let(:record_attrs) { {} }
  let!(:record) { FactoryBot.create(:api_log, record_attrs) }

  context 'when visit valid API Log' do
    let(:record_attrs) { super().merge tags: %w[tag1 tag2], request_id: SecureRandom.uuid }

    before { visit api_log_path(record) }

    it 'should render show page properly' do
      expect(show_page).to have_page_title(text: record.id.to_s)
      expect(show_page.attributes_table).to have_row(:controller, exact_text: record.controller)
      expect(show_page.attributes_table).to have_row(:tags, exact_text: 'tag1, tag2')
      expect(show_page.attributes_table).to have_row(:request_id, exact_text: record.request_id)
    end
  end
end
