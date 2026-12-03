# frozen_string_literal: true

RSpec.describe 'Approve invoice feature', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::InvoicesIndexPage.new }
  let(:show_page) { ActiveAdminPages::InvoicesShowPage.new }
  let(:approved_state_id) { Billing::InvoiceState::APPROVED }
  let!(:invoice) { FactoryBot.create(:invoice, :manual, :pending, :with_vendor_account) }

  context 'when valid data' do
    subject { show_page.action_items.click('Approve') }

    before { visit invoice_path(invoice) }

    it 'should approve invoice', :js do
      subject

      expect(show_page.flashes).to have_flash(:notice, 'Invoice was successful approved')
      expect(invoice.reload).to have_attributes(state_id: approved_state_id)
    end
  end

  context 'when approve from batch action' do
    subject { index_page.modal_dialog.confirm }

    before do
      visit invoices_path
      index_page.batch_actions.select_all
      index_page.batch_actions.click('Approve Selected')
    end

    it 'should approve invoice', :js do
      subject

      expect(index_page.flashes).to have_flash(:notice, 'Invoices are approved!')
      expect(invoice.reload).to have_attributes(state_id: approved_state_id)
    end
  end

  context 'when invalid data', :js do
    subject { show_page.action_items.click('Approve') }

    before do
      allow(BillingInvoice::Approve).to receive(:call).and_raise(BillingInvoice::Approve::Error, 'error')
      visit invoice_path(invoice)
    end

    it 'should render error' do
      subject

      expect(show_page.flashes).to have_flash(:error, 'error')
      expect(BillingInvoice::Approve).to have_received(:call)
    end
  end
end
