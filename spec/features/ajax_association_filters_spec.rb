# frozen_string_literal: true

# Filters over large tables must not render every record of the table as an option.
RSpec.describe 'AJAX association filters', type: :feature do
  include_context :login_as_admin

  let(:index_page) do
    Class.new(ActiveAdminPageObjects::Page) { section :table, ActiveAdminPageObjects::Table }.new
  end

  shared_examples :ajax_association_filter do |label, param|
    it "loads only selected record into #{label} filter" do
      visit index_path(nil)
      expect(page).to have_select(label, options: ['Any'])
      expect(index_page.table).to have_rows(count: 2)

      visit index_path(param => associated.first.id)
      name = associated.first.display_name
      expect(page).to have_select(label, options: ['Any', name], selected: name)
      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table).to have_row(records.first.id)
    end
  end

  context 'on Customer Auth Statistics' do
    let!(:associated) { FactoryBot.create_list(:customers_auth, 2) }
    let!(:records) { associated.map { |item| FactoryBot.create(:customer_auth_stats, customer_auth: item) } }

    def index_path(query) = customer_auth_statistics_path(q: query)

    include_examples :ajax_association_filter, 'Customer Auth', :customer_auth_id_eq
  end

  context 'on Dialpeers' do
    let(:vendor) { FactoryBot.create(:vendor) }
    let!(:associated) { FactoryBot.create_list(:gateway_group, 2, vendor:) }
    let!(:records) do
      associated.map { |item| FactoryBot.create(:dialpeer, vendor:, gateway: nil, gateway_group: item) }
    end

    def index_path(query) = dialpeers_path(q: query)

    include_examples :ajax_association_filter, 'Gateway Group', :gateway_group_id_eq
  end

  context 'on Gateway imports' do
    let!(:associated) { FactoryBot.create_list(:gateway_group, 2) }
    let!(:records) { associated.map { |item| Importing::Gateway.create!(name: item.name, gateway_group: item) } }

    def index_path(query) = importing_gateways_path(q: query)

    include_examples :ajax_association_filter, 'Gateway Group', :gateway_group_id_eq
  end

  context 'on Numberlist Item imports' do
    let!(:associated) { FactoryBot.create_list(:numberlist, 2) }
    let!(:records) { associated.map { |item| FactoryBot.create(:importing_numberlist_item, _numberlist: item) } }

    def index_path(query) = numberlist_item_imports_path(q: query)

    include_examples :ajax_association_filter, 'Numberlist', :numberlist_id_eq
  end

  context 'on Customer Traffic report data' do
    let(:report) { FactoryBot.create(:customer_traffic) }
    let!(:associated) { System::Network.limit(2).to_a }
    let(:stats) do
      { calls_count: 1, short_calls_count: 0, calls_duration: 1, customer_calls_duration: 1, vendor_calls_duration: 1 }
    end

    context 'by destination' do
      let!(:records) { associated.map { |item| Report::CustomerTrafficDataByDestination.create!(report:, network: item, **stats) } }

      def index_path(query) = customer_traffic_customer_traffic_data_by_destinations_path(report, q: query)

      include_examples :ajax_association_filter, 'Network', :dst_network_id_eq
    end

    context 'full' do
      let!(:records) { associated.map { |item| Report::CustomerTrafficDataFull.create!(report:, network: item, **stats) } }

      def index_path(query) = customer_traffic_customer_traffic_data_fulls_path(report, q: query)

      include_examples :ajax_association_filter, 'Network', :dst_network_id_eq
    end
  end

  context 'on Custom CDR report data' do
    let(:report) { FactoryBot.create(:custom_cdr, group_by:) }
    let(:group_by) { %w[customer_auth_id orig_gw_id term_gw_id] }

    def index_path(query) = custom_cdr_custom_items_path(report, q: query)

    { customer_auth: 'Customer Auth', orig_gw: 'Orig GW', term_gw: 'Term GW' }.each do |association, label|
      context "by #{association}" do
        let!(:associated) { FactoryBot.create_list(association == :customer_auth ? :customers_auth : :gateway, 2) }
        let!(:records) { associated.map { |item| FactoryBot.create(:custom_data, report:, association => item) } }

        include_examples :ajax_association_filter, label, :"#{association}_id_eq"

        context 'when report is not grouped by it' do
          let(:group_by) { %w[customer_id] }

          it 'has no such filter' do
            visit index_path(nil)
            expect(page).to have_no_select(label)
          end
        end
      end
    end
  end
end
