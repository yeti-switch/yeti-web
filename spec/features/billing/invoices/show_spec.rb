# frozen_string_literal: true

RSpec.describe 'Invoices show page', js: true, bullet: [:n] do
  subject do
    visit invoice_path(invoice.id)
  end

  include_context :login_as_admin
  let(:show_page) { ActiveAdminPages::InvoicesShowPage.new }
  let!(:invoice) { FactoryBot.create(:invoice, :manual, :pending, :with_vendor_account, reference: 'test-invoice') }

  it 'displays invoice attributes' do
    subject
    expect(show_page.attributes_table).to have_row(:id, exact_text: invoice.id.to_s)
    expect(show_page.attributes_table).to have_row(:uuid, exact_text: invoice.uuid)
    expect(show_page.attributes_table).to have_row(:reference, exact_text: invoice.reference)
    expect(show_page).to have_no_action_item('Files')
  end

  context 'when invoice has document' do
    before do
      FactoryBot.create(:invoice_document, invoice:)
    end

    it 'displays the pdf download link' do
      subject
      expect(show_page.attributes_table).to have_row(:id, exact_text: invoice.id.to_s)
      expect(show_page).to have_action_item('Download PDF')
    end
  end

  context 'when invoice has services_data' do
    let!(:service_type) { FactoryBot.create(:service_type) }
    let!(:service) { FactoryBot.create(:service, type: service_type) }
    let!(:invoice) { FactoryBot.create(:invoice, :manual, :pending, :with_vendor_account, reference: 'test-invoice', service_transactions_count: 5) }
    let!(:invoice_service_data) { create(:invoice_service_data, invoice:, service:) }

    before { visit invoice_path(invoice.id) }

    it 'should render "Services data" tab properly', :js do
      show_page.tabs.switch('Services data')
      expect(show_page.services_table).to have_row_with(:type, 'SPENT')
      expect(show_page.services_table).to have_row_with(:service, service.display_name)
      expect(show_page.panel('By service').body).to have_link service.display_name, href: service_path(service)
    end
  end
end
