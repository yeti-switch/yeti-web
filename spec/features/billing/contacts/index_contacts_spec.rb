# frozen_string_literal: true

# test stub for determining n + 1
RSpec.describe 'Index Billing contacts', type: :feature, js: true do
  include_context :login_as_admin

  it 'visit all contacts' do
    contacts = [create(:contact, :filled), create(:admin_user).billing_contact]
    visit billing_contacts_path
    index_page = ActiveAdminPages::ContactsIndexPage.new
    contacts.each do |contact|
      expect(index_page.table.row(contact.id)).to have_cell(:id, exact_text: contact.id.to_s)
    end
  end
end
