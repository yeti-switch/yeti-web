# frozen_string_literal: true

RSpec.describe 'Billing Transactions Show', js: true, bullet: [:n] do
  subject do
    visit transaction_path(record.id)
  end

  include_context :login_as_admin

  let(:show_page) { ActiveAdminPages::TransactionsShowPage.new }
  let!(:account) { create(:account) }
  let!(:service) { create(:service, account:) }
  let!(:record) { create(:billing_transaction, record_attrs) }
  let(:record_attrs) { { account:, service: } }

  it 'displays correct attributes' do
    subject
    expect(show_page.attributes_table).to have_row(:id, exact_text: record.id.to_s)
    expect(show_page.attributes_table).to have_row(:account, exact_text: record.account.display_name)
    expect(show_page.attributes_table).to have_row(:service, exact_text: record.service.display_name)
    expect(show_page.attributes_table).to have_row(:amount, exact_text: record.amount.to_s)
  end
end
