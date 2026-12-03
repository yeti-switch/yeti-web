# frozen_string_literal: true

RSpec.describe 'Index System SMTP Connections', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::SmtpConnectionsIndexPage.new }

  it 'n+1 checks' do
    system_smtp_connections = create_list(:smtp_connection, 2, :filled)
    visit system_smtp_connections_path
    system_smtp_connections.each do |system_smtp_connection|
      expect(index_page.table.row(system_smtp_connection.id)).to have_cell(:id, exact_text: system_smtp_connection.id.to_s)
    end
  end
end
