# frozen_string_literal: true

RSpec.describe 'Index interval cdr interval items', js: true do
  subject do
    visit report_interval_cdr_interval_items_path report_interval_cdr_id: report.id
  end

  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::IntervalCdrItemsIndexPage.new }

  let!(:report) do
    FactoryBot.create(:interval_cdr, group_by: group_by)
  end
  let!(:interval_data) do
    FactoryBot.create(:interval_data,
                      rateplan: rateplan,
                      report: report,
                      customer: customer,
                      vendor: vendor,
                      destination_rate_policy_id: destination_rate_policy_id,
                      routing_group: routing_group,
                      orig_gw: orig_gw,
                      term_gw: term_gw,
                      destination: destination,
                      dialpeer: dialpeer,
                      customer_auth: customer_auth,
                      vendor_acc: vendor_acc,
                      customer_acc: customer_acc,
                      vendor_invoice: vendor_invoice,
                      customer_invoice: customer_invoice,
                      node: node,
                      pop: pop,
                      dst_country: dst_country,
                      dst_network: dst_network,
                      timestamp: timestamp,
                      aggregated_value: aggregated_value)
  end

  let(:group_by) do
    %w[
      rateplan_id
      routing_group_id
      orig_gw_id
      term_gw_id
      destination_id
      dialpeer_id
      customer_auth_id
      vendor_acc_id
      customer_acc_id
      vendor_id
      customer_id
      vendor_invoice_id
      customer_invoice_id
      node_id
      pop_id
      dst_country_id
      dst_network_id
      destination_rate_policy_id
      disconnect_initiator_id
    ]
  end

  let(:customer) { FactoryBot.create(:customer) }
  let(:vendor) { FactoryBot.create(:vendor) }
  let(:rateplan) { FactoryBot.create(:rateplan) }
  let(:destination_rate_policy_id) { Routing::DestinationRatePolicy::POLICY_FIXED }
  let(:routing_group) { FactoryBot.create(:routing_group) }
  let(:orig_gw) { FactoryBot.create(:gateway) }
  let(:term_gw) { FactoryBot.create(:gateway) }
  let(:destination) { FactoryBot.create(:destination, prefix: '380') }
  let(:dialpeer) { FactoryBot.create(:dialpeer, prefix: '380') }
  let(:customer_auth) { FactoryBot.create(:customers_auth) }
  let(:vendor_acc) { FactoryBot.create(:account) }
  let(:customer_acc) { FactoryBot.create(:account, :with_customer) }
  let(:vendor_invoice) { FactoryBot.create(:invoice, :approved, :auto_full, account: vendor_acc) }
  let(:customer_invoice) { FactoryBot.create(:invoice, :approved, :auto_full, account: customer_acc) }
  let(:node) { FactoryBot.create(:node) }
  let(:pop) { FactoryBot.create(:pop) }
  let(:dst_country) { System::Country.take }
  let(:dst_network) { System::Network.take }
  let(:timestamp) { Time.now.utc }
  let(:aggregated_value) { 755.0 }

  it 'should render index page properly' do
    subject
    expect(index_page).to have_table
    row = index_page.table.row(interval_data.id)
    expect(row).to have_cell(:customer, text: customer.display_name)
    expect(row).to have_cell(:vendor, text: vendor.display_name)
    expect(row).to have_cell(:rateplan, text: rateplan.display_name)
    expect(row).to have_cell(:routing_group, text: routing_group.display_name)
    expect(row).to have_cell(:orig_gw, text: orig_gw.display_name)
    expect(row).to have_cell(:term_gw, text: term_gw.display_name)
    expect(row).to have_cell(:destination, text: destination.display_name)
    expect(row).to have_cell(:dialpeer, text: dialpeer.display_name)
    expect(row).to have_cell(:customer_auth, text: customer_auth.display_name)
    expect(row).to have_cell(:vendor_acc, text: vendor_acc.display_name)
    expect(row).to have_cell(:customer_acc, text: customer_acc.display_name)
    expect(row).to have_cell(:vendor_invoice, text: vendor_invoice.display_name)
    expect(row).to have_cell(:customer_invoice, text: customer_invoice.display_name)
    expect(row).to have_cell(:node, text: node.display_name)
    expect(row).to have_cell(:pop, text: pop.display_name)
    expect(row).to have_cell(:dst_country, text: dst_country.display_name)
    expect(row).to have_cell(:dst_network, text: dst_network.display_name)
    expect(row).to have_cell(:destination_rate_policy, text: 'Fixed')
    expect(row).to have_cell(:disconnect_initiator, text: 'Switch')
  end

  describe 'csv', js: false do
    subject do
      super()
      click_on 'CSV'
    end

    let(:expected_filename) { "interval-items-#{Time.zone.today.strftime('%F')}.csv" }

    let(:expected_csv) do
      headers = [
        'Rateplan',
        'Routing group',
        'Orig gw',
        'Term gw',
        'Destination',
        'Dialpeer',
        'Customer auth',
        'Vendor acc',
        'Customer acc',
        'Vendor',
        'Customer',
        'Vendor invoice',
        'Customer invoice',
        'Node',
        'Pop',
        'Dst country',
        'Dst network',
        'Destination rate policy',
        'Disconnect initiator',
        'Timestamp',
        'Aggregated value'
      ]
      rows = [
        [
          rateplan.display_name,
          routing_group.display_name,
          orig_gw.display_name,
          term_gw.display_name,
          destination.display_name,
          dialpeer.display_name,
          customer_auth.display_name,
          vendor_acc.display_name,
          customer_acc.display_name,
          vendor.display_name,
          customer.display_name,
          vendor_invoice.display_name,
          customer_invoice.display_name,
          node.display_name,
          pop.display_name,
          dst_country.display_name,
          dst_network.display_name,
          'Fixed',
          'Switch',
          timestamp.to_s,
          aggregated_value.to_s
        ]
      ]

      [headers, *rows]
    end

    it 'downloads correct csv' do
      subject
      expect(page.response_headers['Content-Disposition']).to eq("attachment; filename=\"#{expected_filename}\"")
      expect(page.status_code).to eq(200)
      expect(page.response_headers['Content-Type']).to eq('text/csv; charset=utf-8')
      expect(page_csv).to match_array(expected_csv)
    end
  end
end
