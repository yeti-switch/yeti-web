# frozen_string_literal: true

RSpec.describe 'Show Log Email log', type: :feature do
  include_context :login_as_admin

  let(:show_page) { ActiveAdminPages::EmailLogsShowPage.new }

  context 'when the message body contains script' do
    let(:email_log) do
      create(:email_log, msg: '<div>hello body</div><script>alert(1)</script>')
    end

    before { visit log_email_log_path(email_log) }

    it 'renders the body in a sandboxed iframe' do
      iframe = show_page.attributes_table.row(:msg).first('iframe') # no page object for the sandboxed iframe
      expect(iframe).to be_present
      expect(iframe['sandbox']).to eq('')
    end

    it 'escapes the body into srcdoc rather than the page DOM' do
      expect(page.body).to include('srcdoc=')
      expect(page.body).to include('&lt;script&gt;alert(1)&lt;/script&gt;')
      expect(page.body).not_to include('<script>alert(1)</script>')
    end
  end

  context 'when the message body is blank' do
    let(:email_log) { create(:email_log, msg: nil) }

    it 'shows the page without an email body iframe' do
      visit log_email_log_path(email_log)
      expect(page).to have_content(email_log.subject)
      within(show_page.attributes_table.row(:msg)) do
        expect(page).to have_no_css('iframe') # no page object for the sandboxed iframe
      end
    end
  end
end
