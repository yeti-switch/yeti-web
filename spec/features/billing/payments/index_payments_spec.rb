# frozen_string_literal: true

RSpec.describe 'Index Payments', type: :feature, js: true do
  subject do
    visit payments_path
    filter_records!
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::PaymentsIndexPage.new }
  let(:filter_records!) { nil }
  let!(:payments) do
    [
      create(:payment),
      create(:payment, :pending),
      create(:payment, :canceled)
    ]
  end

  it 'displays correct table' do
    subject
    expect(index_page.table).to have_rows(count: payments.count)
    payments.each do |payment|
      row = index_page.table.row(payment.id)
      expect(row).to have_cell(:id, exact_text: payment.id.to_s)
      expect(row).to have_cell(:account, exact_text: payment.account.display_name)
      expect(row).to have_cell(:type, exact_text: payment.type_name.upcase)
      expect(row).to have_cell(:status, exact_text: payment.status.upcase)
      expect(row).to have_cell(:rolledback_at, exact_text: '')
    end
  end

  context 'with filter by Account' do
    let!(:account) { FactoryBot.create(:account) }
    let!(:filtered_payments) { create_list(:payment, 2, account:) }
    let(:filter_records!) do
      index_page.filters.filter(:account_id_eq).select_option(account.display_name, search: account.display_name)
      index_page.filters.submit
    end

    before do
      another_account = FactoryBot.create(:account, :filled)
      create(:payment, account: another_account)
    end

    it 'displays filtered records' do
      subject

      expect(index_page.table).to have_rows(count: filtered_payments.size)
      filtered_payments.each do |payment|
        row = index_page.table.row(payment.id)
        expect(row).to have_cell(:id, exact_text: payment.id.to_s)
        expect(row).to have_cell(:account, exact_text: account.display_name)
      end

      within(index_page.filters.root_element) do
        expect(page).to have_field_tom_select('ACCOUNT', with: account.display_name)
      end
    end
  end

  context 'with filter by Status' do
    let(:filtered_payments) { [payments[1]] }
    let(:filter_records!) do
      index_page.filters.filter(:status_id).select_option('pending')
      index_page.filters.submit
    end

    it 'displays filtered records' do
      subject

      expect(index_page.table).to have_rows(count: filtered_payments.size)
      filtered_payments.each do |payment|
        row = index_page.table.row(payment.id)
        expect(row).to have_cell(:id, exact_text: payment.id.to_s)
        expect(row).to have_cell(:status, exact_text: 'PENDING')
      end

      within(index_page.filters.root_element) do
        expect(page).to have_field_tom_select('STATUS', with: 'pending')
      end
    end
  end

  context 'with filter by Type' do
    let(:filtered_payments) { [payments[0]] }
    let(:filter_records!) do
      index_page.filters.filter(:type_id).select_option('manual')
      index_page.filters.submit
    end

    it 'displays filtered records' do
      subject

      expect(index_page.table).to have_rows(count: filtered_payments.size)
      filtered_payments.each do |payment|
        row = index_page.table.row(payment.id)
        expect(row).to have_cell(:id, exact_text: payment.id.to_s)
        expect(row).to have_cell(:type, exact_text: 'MANUAL')
      end

      within(index_page.filters.root_element) do
        expect(page).to have_field_tom_select('TYPE', with: 'manual')
      end
    end
  end
end
