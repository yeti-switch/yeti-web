# frozen_string_literal: true

RSpec.describe 'Filter Destination records', :js do
  subject do
    visit destinations_path(visit_params)
    filter_records_and_submit!
  end

  let(:index_page) { ActiveAdminPages::DestinationsIndexPage.new }
  let(:visit_params) { {} }
  let(:filter_records_and_submit!) do
    filter_records
    index_page.filters.submit
  end

  include_context :login_as_admin

  context 'filter by tagged' do
    let!(:other_destinations_list) { create_list :destination, 2 }

    let(:filter_records) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'TAGGED', with: filter_value
      end
    end

    let!(:tag) { create :routing_tag, :ua }
    let!(:customers_auth_tagged) { create :destination, routing_tag_ids: [tag.id] }

    context 'with filter by tagged' do
      let(:filter_value) { 'Yes' }

      it 'returns records with any tag' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row_with(:id, customers_auth_tagged.id.to_s)
        within(index_page.filters.root_element) do
          expect(page).to have_field_tom_select('TAGGED', with: filter_value)
        end
      end
    end

    context 'with filter by not tagged' do
      let(:filter_value) { 'No' }

      it 'returns record without any tag' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: other_destinations_list.count)
        other_destinations_list.each { |d| expect(index_page.table).to have_row_with(:id, d.id.to_s) }
        within(index_page.filters.root_element) do
          expect(page).to have_field_tom_select('TAGGED', with: filter_value)
        end
      end
    end

    context 'filter by routing tag ids contains' do
      let(:filter_records) do
        within(index_page.filters.root_element) do
          fill_in_tom_select 'ROUTING TAG IDS CONTAINS', with: tags.first.name, multiple: true
          fill_in_tom_select 'ROUTING TAG IDS CONTAINS', with: tags.second.name, multiple: true
          expect(page).to have_field_tom_select('ROUTING TAG IDS CONTAINS', with: tags.first.name, exact: false)
          expect(page).to have_field_tom_select('ROUTING TAG IDS CONTAINS', with: tags.second.name, exact: false)
        end
      end

      context '"ROUTING TAG IDS CONTAINS"' do
        let(:tags) { create_list(:routing_tag, 2) }
        let!(:destinations_tag_contains) { create :destination, routing_tag_ids: [tags.first.id, tags.second.id] }

        it 'returns one record with routing_tag only' do
          subject

          expect(index_page).to have_table
          expect(index_page.table).to have_rows(count: 1)
          expect(index_page.table).to have_row_with(:id, destinations_tag_contains.id.to_s)
        end
      end
    end
  end

  context 'filter by routing for contains' do
    let!(:destination) { create :destination, prefix: 'test' }

    context 'with filter by valid value' do
      let(:filter_value) { 'test1111' }
      let(:filter_records) do
        index_page.filters.filter(:routing_for_contains).fill_in(with: filter_value)
      end

      it 'shoul be return one record' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row_with(:id, destination.id.to_s)
        expect(index_page.filters.filter(:routing_for_contains)).to have_value(filter_value)
      end
    end

    context 'with filter by invalid value' do
      let(:filter_value) { 'invalid_prefix' }
      let(:filter_records) do
        index_page.filters.filter(:routing_for_contains).fill_in(with: filter_value)
      end

      it 'shoul be return zero record' do
        subject

        expect(page).to have_text('No Destinations found')
        expect(index_page).to have_no_table
        expect(index_page.filters.filter(:routing_for_contains)).to have_value(filter_value)
      end
    end
  end

  context 'filter by routing tags count' do
    let!(:other_destinations) { create_list :destination, 2 }
    let!(:tags) { create_list :routing_tag, 3 }
    let!(:destination_tagged) { create :destination, routing_tag_ids: tags.map(&:id) }

    context 'when user set negative tags count' do
      let(:filter_records) do
        index_page.filters.filter(:routing_tag_ids_count).fill_in(with: negative_value)
        expect(index_page.filters.filter(:routing_tag_ids_count)).to have_value(negative_value)
      end

      let(:negative_value) { -2 }

      it 'shoul be return all destinations' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: (other_destinations << destination_tagged).size)
        expect(index_page.table).to have_row_with(:id, destination_tagged.id.to_s)
      end
    end

    context 'when user set correct tags count' do
      let(:filter_records) do
        index_page.filters.filter(:routing_tag_ids_count).fill_in(with: tags.size)
        expect(index_page.filters.filter(:routing_tag_ids_count)).to have_value(tags.size)
      end

      it 'shoul be return destinations with correct routing tags count' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row_with(:id, destination_tagged.id.to_s)
      end

      context 'when set specific routing tag cover and routing tag count' do
        let(:filter_records) do
          index_page.filters.filter(:routing_tag_ids_count).fill_in(with: 1)
          within(index_page.filters.root_element) do
            fill_in_tom_select 'ROUTING TAG IDS COVERS', with: specific_tag.name, multiple: true
          end
          expect(index_page.filters.filter(:routing_tag_ids_count)).to have_value(1)
          within(index_page.filters.root_element) do
            expect(page).to have_field_tom_select('ROUTING TAG IDS COVERS', with: specific_tag.name, exact: false)
          end
        end
        let!(:specific_tag) { tags.first }
        let!(:destination_with_one_tag) { create :destination, routing_tag_ids: [specific_tag.id] }

        it 'should return only destinations with specific tag' do
          subject

          expect(index_page).to have_table
          expect(index_page.table).to have_rows(count: 1)
          expect(index_page.table.row(destination_with_one_tag.id)).to have_cell(:routing_tags, text: specific_tag.name.upcase)
        end
      end

      context 'when there are no destinations wtih specified routing tags count' do
        let(:filter_records) do
          index_page.filters.filter(:routing_tag_ids_count).fill_in(with: tags.size + 1)
          expect(index_page.filters.filter(:routing_tag_ids_count)).to have_value(tags.size + 1)
        end

        it 'shouldn`t return any rows' do
          subject

          expect(index_page).to have_no_table
          expect(page).to have_text('No Destinations found')
        end
      end
    end
  end

  context 'when query has filter by routing_tag_ids_covers' do
    let(:filter_records_and_submit!) {}
    let(:visit_params) { { q: { routing_tag_ids_covers: filter_value } } }

    context 'when filter by valid routing tag ids' do
      let(:filter_value) { [tags.first.id.to_s, tags.third.id.to_s] }

      let!(:tags) do
        [create(:routing_tag, :ua), create(:routing_tag, :us), create(:routing_tag, name: 'test')]
      end
      let!(:destination) { create(:destination, destination_attrs) }
      let(:destination_attrs) do
        {
          routing_tag_ids: tags.map(&:id),
          routing_tag_mode_id: Routing::RoutingTagMode::MODE_OR
        }
      end
      before { create(:destination) }

      it 'returns correct records' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row_with(:id, destination.id.to_s)
        within(index_page.filters.root_element) do
          expect(page).to have_field_tom_select('ROUTING TAG IDS COVERS', with: tags.first.name)
          expect(page).to have_field_tom_select('ROUTING TAG IDS COVERS', with: tags.third.name)
        end
      end
    end

    context 'when filter by invalid routing tag id' do
      let(:filter_value) { ['1], routing_tag_mode_id)>0; SELECT * FROM class4.destinations '] }
      before { create(:destination) }

      it 'returns empty table' do
        subject

        expect(index_page).to have_no_table
        expect(page).to have_text 'No Destinations found'
      end
    end

    context 'when filter by huge tag id number' do
      let(:filter_value) { ['999999999999999999999999999999999999999999999'] }
      before { create(:destination) }

      it 'returns empty table' do
        subject

        expect(index_page).to have_no_table
        expect(page).to have_text 'No Destinations found'
      end
    end
  end

  context 'filter by Rateplan', js: false do
    subject { index_page.filters.submit }

    let!(:rate_group) { FactoryBot.create(:rate_group) }
    let!(:rate_group_second) { FactoryBot.create(:rate_group) }
    let!(:rateplan) { FactoryBot.create(:rateplan, rate_groups: [rate_group, rate_group_second]) }
    let!(:record) { FactoryBot.create(:destination, rate_group:) }

    before do
      visit destinations_path
      select rateplan.name, from: 'Rateplan'
    end

    it 'should render filtered records only' do
      subject

      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table).to have_row_with(:id, record.id.to_s)
    end
  end

  describe 'filter by network type' do
    let(:filter_records) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'NETWORK TYPE', with: network_type.name
      end
    end

    let!(:network_type) { FactoryBot.create(:network_type) }
    let!(:network) { FactoryBot.create(:network, network_type:) }
    let!(:network_prefix) { FactoryBot.create(:network_prefix, prefix: '892715892', network:) }
    let!(:record) { FactoryBot.create(:destination, prefix: '892715892') }

    before do
      FactoryBot.create_list(:destination, 3)
    end

    it 'should be return filtered record' do
      subject

      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table).to have_row(record.id)

      within(index_page.filters.root_element) do
        expect(page).to have_field_tom_select('NETWORK TYPE', with: network_type.name)
      end
    end
  end
end
