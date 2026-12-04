# frozen_string_literal: true

RSpec.describe 'Index package counters', type: :feature, js: true do
  subject do
    visit package_counters_path
    filter_records!
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::PackageCountersIndexPage.new }
  let(:filter_records!) { nil }
  let!(:counters) do
    [
      create(:billing_package_counter),
      create(:billing_package_counter, exclude: true),
      create(:billing_package_counter, exclude: false)
    ]
  end

  it 'displays correct table' do
    subject
    expect(index_page.table).to have_rows(count: counters.count)
    counters.each do |c|
      row = index_page.table.row(c.id)
      expect(row).to have_cell(:id, exact_text: c.id.to_s)
      expect(row).to have_cell(:account, exact_text: c.account.display_name)
      expect(row).to have_cell(:service, exact_text: c.service.display_name)
      expect(row).to have_cell(:prefix, exact_text: c.prefix.to_s)
      expect(row).to have_cell(:duration, exact_text: c.duration.to_s)
    end
  end

  context 'with filter by Account' do
    let!(:account) { FactoryBot.create(:account) }
    let!(:filtered_counters) { create_list(:billing_package_counter, 2, account:) }
    let(:filter_records!) do
      index_page.filters.filter(:account_id_eq).select_option(account.display_name, search: account.name)
      index_page.filters.submit
    end

    before do
      another_account = FactoryBot.create(:account, :filled)
      create(:billing_package_counter, account: another_account)
    end

    it 'displays filtered records' do
      subject

      expect(index_page.table).to have_rows(count: filtered_counters.size)
      filtered_counters.each do |c|
        row = index_page.table.row(c.id)
        expect(row).to have_cell(:id, exact_text: c.id.to_s)
        expect(row).to have_cell(:account, exact_text: account.display_name)
      end

      within(index_page.filters.root_element) do
        expect(page).to have_field_tom_select('ACCOUNT', with: account.display_name)
      end
    end
  end
end
