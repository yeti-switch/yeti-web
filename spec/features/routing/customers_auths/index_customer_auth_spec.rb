# frozen_string_literal: true

RSpec.describe 'Index Customer Auths', type: :feature do
  subject do
    visit customers_auths_path(index_params)
    apply_filters!
  end

  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::CustomersAuthsIndexPage.new }
  let(:index_params) { {} }
  let(:apply_filters!) { nil }

  let!(:customer_auths) do
    create_list(:customers_auth, 2, :filled)
  end

  it 'shows correct table' do
    subject

    expect(index_page.table).to have_rows(count: customer_auths.size)

    customer_auths.each do |customer_auth|
      within(index_page.table.row(customer_auth.id).cell(:id)) do
        expect(page).to have_link(
                          customer_auth.id.to_s,
                          exact: true,
                          href: customers_auth_path(customer_auth.id)
                        )
      end
    end
  end

  context 'with filter by customer only', js: true do
    let(:apply_filters!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'CUSTOMER', with: customer.name, exact_label: true, search: true
      end
      index_page.filters.submit
    end

    let!(:customer) { create(:customer) }
    let!(:filtered_customer_auths) do
      create_list(:customers_auth, 2, :filled, customer: customer)
    end

    it 'shows only filtered rows' do
      subject

      expect(index_page.table).to have_rows(count: filtered_customer_auths.size)
      filtered_customer_auths.each do |customer_auth|
        expect(index_page.table).to have_row_with(:id, customer_auth.id.to_s)
      end
    end
  end

  context 'with filter by customer and account', js: true do
    let(:apply_filters!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'CUSTOMER', with: customer.name, exact_label: true, search: true
        fill_in_tom_select 'ACCOUNT', with: account.name, exact_label: true, search: true
      end
      index_page.filters.submit
    end

    let!(:customer) { create(:customer) }
    let!(:account) { create(:account, contractor: customer) }
    let!(:filtered_customer_auths) do
      create_list(:customers_auth, 2, :filled, customer: customer, account: account)
    end

    before do
      # ignored because belongs to another account
      create(:customers_auth, :filled, customer: customer)
    end

    it 'shows only filtered rows' do
      subject

      expect(index_page.table).to have_rows(count: filtered_customer_auths.size)
      filtered_customer_auths.each do |customer_auth|
        expect(index_page.table).to have_row_with(:id, customer_auth.id.to_s)
      end
    end
  end

  context 'with filter by account only', js: true do
    let(:apply_filters!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'ACCOUNT', with: account.name, exact_label: true, search: true
      end
      index_page.filters.submit
    end

    let!(:customer) { create(:customer) }
    let!(:account) { create(:account, contractor: customer) }
    let!(:filtered_customer_auths) do
      create_list(:customers_auth, 2, :filled, customer: customer, account: account)
    end

    before do
      # ignored because belongs to another account
      create(:customers_auth, :filled, customer: customer)
    end

    it 'shows only filtered rows' do
      subject

      expect(index_page.table).to have_rows(count: filtered_customer_auths.size)
      filtered_customer_auths.each do |customer_auth|
        expect(index_page.table).to have_row_with(:id, customer_auth.id.to_s)
      end
    end
  end

  context 'with filter by customer and gateway', js: true do
    let(:apply_filters!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'CUSTOMER', with: customer.name, exact_label: true, search: true
        fill_in_tom_select 'GATEWAY', with: gateway.name, exact_label: true, search: true
      end
      index_page.filters.submit
    end

    let!(:customer) { create(:customer) }
    let!(:gateway) { create(:gateway, :with_incoming_auth, contractor: customer) }
    let!(:filtered_customer_auths) do
      create_list(:customers_auth, 2, :filled, customer: customer, gateway: gateway)
    end

    before do
      # ignored because belongs to another gateway
      create(:customers_auth, :filled, customer: customer)
    end

    it 'shows only filtered rows' do
      subject

      expect(index_page.table).to have_rows(count: filtered_customer_auths.size)
      filtered_customer_auths.each do |customer_auth|
        expect(index_page.table).to have_row_with(:id, customer_auth.id.to_s)
      end
    end
  end

  context 'with filter by contractors gateway', js: true do
    let(:apply_filters!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'GATEWAY', with: gateway.name, exact_label: true, search: true
      end
      index_page.filters.submit
    end

    let!(:customer) { create(:customer) }
    let!(:gateway) { create(:gateway, :with_incoming_auth, contractor: customer) }
    let!(:filtered_customer_auths) do
      create_list(:customers_auth, 2, :filled, customer: customer, gateway: gateway)
    end

    before do
      # ignored because belongs to another gateway
      create(:customers_auth, :filled, customer: customer)
    end

    it 'shows only filtered rows' do
      subject

      expect(index_page.table).to have_rows(count: filtered_customer_auths.size)
      filtered_customer_auths.each do |customer_auth|
        expect(index_page.table).to have_row_with(:id, customer_auth.id.to_s)
      end
    end
  end

  context 'with filter by shared gateway', js: true do
    let(:apply_filters!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'GATEWAY', with: gateway.name, exact_label: true, search: true
      end
      index_page.filters.submit
    end

    let!(:customer) { create(:customer) }
    let!(:another_customer) { create(:customer) }
    let!(:gateway) { create(:gateway, :with_incoming_auth, is_shared: true) }
    let!(:filtered_customer_auths) do
      [
        create(:customers_auth, :filled, customer: customer, gateway: gateway),
        create(:customers_auth, :filled, customer: another_customer, gateway: gateway)
      ]
    end

    before do
      # ignored because belongs to another gateway
      create(:customers_auth, :filled, customer: customer)
    end

    it 'shows only filtered rows' do
      subject

      expect(index_page.table).to have_rows(count: filtered_customer_auths.size)
      filtered_customer_auths.each do |customer_auth|
        expect(index_page.table).to have_row_with(:id, customer_auth.id.to_s)
      end
    end
  end
end
