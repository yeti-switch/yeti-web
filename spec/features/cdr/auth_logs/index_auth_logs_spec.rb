# frozen_string_literal: true

RSpec.describe 'Auth Logs Index', type: :feature do
  include_context :login_as_admin
  include_context :clean_cdr_db

  it 'n+1 checks' do
    auth_logs = create_list(:auth_log, 2, :with_id)
    visit auth_logs_path
    index_page = ActiveAdminPages::AuthLogsIndexPage.new
    auth_logs.each do |auth_log|
      expect(index_page.table.row(auth_log.id)).to have_cell(:id, exact_text: auth_log.id.to_s)
    end
  end
end
