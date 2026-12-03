# frozen_string_literal: true

RSpec.describe 'Index Invoices', type: :feature, bullet: [:n] do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::InvoicesIndexPage.new }
  before do
    Billing::Invoice.delete_all
  end
  let!(:invoices) { FactoryBot.create_list(:invoice, 2, :manual, :pending, :with_vendor_account) }

  it 'n+1 checks' do
    visit invoices_path
    invoices.each do |invoice|
      expect(index_page.table.row(invoice.id)).to have_cell(:id, exact_text: invoice.id.to_s)
    end
  end
end
