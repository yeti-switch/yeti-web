# frozen_string_literal: true

RSpec.describe 'Index Invoice templates', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::InvoiceTemplatesIndexPage.new }

  it 'n+1 checks' do
    invoice_templates = create_list(:invoice_template, 2)
    visit invoice_templates_path
    invoice_templates.each do |itp|
      expect(index_page.table.row(itp.id)).to have_cell(:id, exact_text: itp.id.to_s)
    end
  end
end
