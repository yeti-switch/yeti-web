# frozen_string_literal: true

RSpec.describe 'Index Log Email logs', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    log_email_logs = create_list(:email_log, 2)
    visit log_email_logs_path
    index_page = ActiveAdminPages::EmailLogsIndexPage.new
    log_email_logs.each do |log_email_log|
      expect(index_page.table.row(log_email_log.id)).to have_cell(:id, exact_text: log_email_log.id.to_s)
    end
  end
end
