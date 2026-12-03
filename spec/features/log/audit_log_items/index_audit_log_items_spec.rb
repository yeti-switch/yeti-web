# frozen_string_literal: true

RSpec.describe 'Index Log Audit log items', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    audit_log_items = create_list(:audit_log_item, 2)
    visit audit_log_items_path
    index_page = ActiveAdminPages::AuditLogItemsIndexPage.new
    audit_log_items.each do |audit_log_item|
      expect(index_page.table.row(audit_log_item.id)).to have_cell(:id, exact_text: audit_log_item.id.to_s)
    end
  end
end
