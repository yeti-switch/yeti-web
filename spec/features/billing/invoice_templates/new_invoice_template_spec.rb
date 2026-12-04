# frozen_string_literal: true

RSpec.describe 'Create new Invoice Template', type: :feature do
  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::InvoiceTemplatesFormPage.new }
  let(:html_template) { '<html><body>{{ invoice.reference }}</body></html>' }
  let(:filename_template) { 'invoice-{{invoice.reference}}' }
  let(:attributes) do
    {
      name: 'new template',
      filename_template: filename_template,
      html_template: html_template
    }
  end

  before do
    visit new_invoice_template_path
    attributes.each do |key, value|
      form_page.form.field(key).fill(value)
    end
  end

  it 'creates new invoice template succesfully' do
    form_page.form.submit
    expect(form_page.flashes).to have_flash(:notice, 'Invoice template was successfully created.')

    expect(Billing::InvoiceTemplate.last).to have_attributes(
      name: attributes[:name],
      filename_template: filename_template,
      html_template: html_template
    )
  end
end
