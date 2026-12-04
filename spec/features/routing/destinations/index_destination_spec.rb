# frozen_string_literal: true

RSpec.describe 'Index Destinations', type: :feature, js: true do
  subject do
    visit destinations_path
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::DestinationsIndexPage.new }
  let!(:destinations) { create_list(:destination, 2, :filled) }

  it 'n+1 checks' do
    subject
    destinations.each do |destination|
      expect(index_page.table.row(destination.id)).to have_cell(:id, exact_text: destination.id.to_s)
    end
  end

  context 'with expired scope' do
    subject do
      visit destinations_path(scope: 'expired')
    end

    let!(:expired_destinations) do
      create_list(:destination, 3, valid_from: 2.days.ago, valid_till: 1.hour.ago)
    end

    before do
      create(:destination, valid_from: 1.day.ago, valid_till: 1.day.from_now)
    end

    it 'responds with correct rows' do
      subject
      expect(index_page.table).to have_rows(count: expired_destinations.size)
      expired_destinations.each do |destination|
        expect(index_page.table).to have_row_with(:id, destination.id.to_s)
      end
    end
  end

  context 'when filter by country and network' do
    let!(:country) { System::Country.find_by!(name: 'United States') }
    let!(:network) { create(:network, name: 'some network') }
    let!(:network_prefix) { create(:network_prefix, country: country, network: network, prefix: '123') }
    let!(:matched_record) { create(:destination, prefix: network_prefix.prefix) }
    before do
      canada = System::Country.find_by!(name: 'Canada')
      other_network = create(:network, name: 'other network')
      create(:network_prefix, country: canada, network: other_network, prefix: '23435678')
    end

    it 'selects correct network' do
      subject

      page.scroll_to(index_page.filters_footer.root_element)
      within(index_page.filters.root_element) do
        fill_in_tom_select('COUNTRY', with: country.display_name)
        fill_in_tom_select('NETWORK', with: network.name, search: true)
      end
      index_page.filters.submit

      expect(index_page.table).to have_row(matched_record.id)
      expect(index_page.table.row(matched_record.id)).to have_cell(:id, exact_text: matched_record.id.to_s)
      expect(index_page.table).to have_rows(count: 1)
    end
  end
end
