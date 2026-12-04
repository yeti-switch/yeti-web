# frozen_string_literal: true

RSpec.describe 'Active Calls Index', js: true do
  subject do
    stub_jrpc_show_calls!
    visit active_calls_path(visit_params)
    filter_records!
  end

  include_context :login_as_admin
  include_context :stub_parallel_map

  let(:index_page) { ActiveAdminPages::ActiveCallsIndexPage.new }
  let(:visit_params) { nil }
  let(:filter_records!) { nil }
  let(:stub_jrpc_show_calls!) do
    stub_jrpc_request(node.rpc_endpoint, 'yeti.show.calls', []).and_return(
      calls_attributes.map(&:stringify_keys)
    )
  end

  let!(:node) { FactoryBot.create(:node) }

  context 'when filter by Node' do
    let(:filter_records!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'NODE', with: node.name
      end
      index_page.filters.submit
    end
    let(:calls_attributes) do
      [
        FactoryBot.attributes_for(:active_call, :filled, node_id: node.id),
        FactoryBot.attributes_for(:active_call, :filled, node_id: node.id)
      ]
    end

    before { FactoryBot.create(:node) }

    it 'renders table' do
      subject
      expect(index_page).to have_page_title(text: 'Active Calls')
      expect(page).to have_field_tom_select('NODE', with: node.name)
      expect(index_page.table).to have_rows(count: 2)
      expect(index_page.table).to have_row_with(:duration, calls_attributes.first[:duration].to_i.to_s)
      expect(index_page.table).to have_row_with(:duration, calls_attributes.second[:duration].to_i.to_s)
    end
  end

  context 'when filter by Customer' do
    let(:filter_records!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'CUSTOMER', with: customer.name, search: true
      end
      index_page.filters.submit
    end
    let(:calls_attributes) do
      [
        FactoryBot.attributes_for(:active_call, :filled, node_id: node.id, customer_id: customer.id),
        FactoryBot.attributes_for(:active_call, :filled, node_id: node.id, customer_id: another_customer.id)
      ]
    end

    let!(:customer) { create(:customer) }
    let!(:another_customer) { create(:customer) }

    it 'renders table' do
      subject
      expect(index_page).to have_page_title(text: 'Active Calls')
      expect(page).to have_field_tom_select('CUSTOMER', with: customer.display_name)
      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table).to have_row_with(:customer, customer.display_name)
    end
  end

  context 'when filter by Vendor Account' do
    let(:filter_records!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'VENDOR ACCOUNT', with: account.name, search: true
      end
      index_page.filters.submit
    end
    let(:calls_attributes) do
      [
        FactoryBot.attributes_for(:active_call, :filled, vendor_acc_id: account.id),
        FactoryBot.attributes_for(:active_call, :filled, vendor_acc_id: another_account.id)
      ]
    end

    let!(:account) { create(:account) }
    let!(:another_account) { create(:account) }

    it 'renders filtered results' do
      subject
      expect(index_page).to have_page_title(text: 'Active Calls')
      expect(page).to have_field_tom_select('VENDOR ACCOUNT', with: account.display_name)
      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table).to have_row_with(:duration, calls_attributes.first[:duration].to_i.to_s)
    end
  end

  context 'when filter by Customer Account' do
    let(:filter_records!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'CUSTOMER ACCOUNT', with: account.name, search: true
      end
      index_page.filters.submit
    end
    let(:calls_attributes) do
      [
        FactoryBot.attributes_for(:active_call, :filled, customer_acc_id: account.id),
        FactoryBot.attributes_for(:active_call, :filled, customer_acc_id: another_account.id)
      ]
    end

    let!(:account) { create(:account, contractor: create(:customer)) }
    let!(:another_account) { create(:account, contractor: create(:customer)) }

    it 'renders filtered results' do
      subject
      expect(index_page).to have_page_title(text: 'Active Calls')
      expect(page).to have_field_tom_select('CUSTOMER ACCOUNT', with: account.display_name)
      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table).to have_row_with(:duration, calls_attributes.first[:duration].to_i.to_s)
    end
  end

  context 'without filters' do
    let(:stub_jrpc_show_calls!) { nil }

    it 'renders no table' do
      subject
      expect(index_page).to have_page_title(text: 'Active Calls')
      expect(index_page).to have_blank_slate(text: 'Please, specify at least 1 filter')
      expect(index_page.flashes).to have_no_flash(:error)
      expect(index_page.flashes).to have_no_flash(:warning)
      expect(index_page).to have_no_table
    end
  end

  context 'when connection failed' do
    let(:visit_params) do
      { q: { node_id_eq: node.id } }
    end
    let(:stub_jrpc_show_calls!) do
      stub_jrpc_connect_error(node.rpc_endpoint)
    end

    it 'renders no table' do
      subject
      expect(index_page).to have_page_title(text: 'Active Calls')
      expect(index_page).to have_blank_slate(text: 'No Active Calls found')
      expect(index_page.flashes).to have_no_flash(:error)
      expect(index_page.flashes).to have_no_flash(:warning)
      expect(index_page).to have_no_table
    end

    include_examples :does_not_capture_error do
      let(:does_not_capture_error_subject) do
        subject
        expect(index_page).to have_page_title(text: 'Active Calls')
      end
    end
  end
end
