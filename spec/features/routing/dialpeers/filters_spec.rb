# frozen_string_literal: true

RSpec.describe 'Filter dialpeer records', :js do
  subject do
    visit dialpeers_path
    filter_records
    index_page.filters.submit
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::DialpeersIndexPage.new }

  let!(:other_dialpeers) { create_list :dialpeer, 2 }

  describe 'filter by tagged' do
    let(:filter_records) do
      index_page.filters.filter(:tagged).select_option(filter_value)
    end

    let!(:tag) { create :routing_tag }
    let!(:dialpeer_tagged) { create :dialpeer, routing_tag_ids: [tag.id] }

    context 'with filter by tagged' do
      let(:filter_value) { 'Yes' }

      it 'returns records with any tag' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows count: 1
        expect(index_page.table).to have_row_with :id, dialpeer_tagged.id.to_s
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
        expect(index_page.table).to have_rows count: other_dialpeers.count
        other_dialpeers.each do |p|
          expect(index_page.table).to have_row(p.id)
          expect(index_page.table.row(p.id)).to have_cell(:id, exact_text: p.id.to_s)
        end
        within(index_page.filters.root_element) do
          expect(page).to have_field_tom_select('TAGGED', with: filter_value)
        end
      end
    end

    describe 'filter by routing tag ids contains' do
      let(:filter_records) do
        contains_filter = index_page.filters.filter(:routing_tag_ids_array_contains)
        contains_filter.select_option(tags.first.name)
        contains_filter.select_option(tags.second.name)
        within(index_page.filters.root_element) do
          expect(page).to have_field_tom_select('ROUTING TAG IDS CONTAINS', with: tags.first.name, exact: false)
          expect(page).to have_field_tom_select('ROUTING TAG IDS CONTAINS', with: tags.second.name, exact: false)
        end
      end

      context '"ROUTING TAG IDS CONTAINS"' do
        let(:tags) { create_list(:routing_tag, 2) }

        let!(:dialpeer_tag_countains) { create :dialpeer, routing_tag_ids: [tags.first.id, tags.second.id] }

        it 'returns one record with routing_tag only' do
          subject

          expect(index_page).to have_table
          expect(index_page.table).to have_rows count: 1
          expect(index_page.table).to have_row_with :id, dialpeer_tag_countains.id.to_s
        end
      end
    end
  end

  describe 'filter by routing tags count' do
    let!(:tags) { create_list :routing_tag, 3 }
    let!(:dialpeer_tagged) { create :dialpeer, routing_tag_ids: tags.map(&:id) }

    context 'when user set negative tags count' do
      let(:filter_records) do
        count_filter = index_page.filters.filter(:routing_tag_ids_count)
        count_filter.fill_in(with: negative_value)
        expect(count_filter).to have_value(negative_value)
      end

      let(:negative_value) { -2 }

      it 'shoul be return all dialpeers' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows count: (other_dialpeers << dialpeer_tagged).size
        expect(index_page.table).to have_row_with :id, dialpeer_tagged.id.to_s
      end
    end

    context 'when user set correct tags count' do
      let(:filter_records) do
        count_filter = index_page.filters.filter(:routing_tag_ids_count)
        count_filter.fill_in(with: tags.size)
        expect(count_filter).to have_value(tags.size)
      end

      it 'shoul be return dialpeers with correct routing tags count' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows count: 1
        expect(index_page.table).to have_row_with :id, dialpeer_tagged.id.to_s
      end

      context 'when set specific routing tag cover and routing tag count' do
        let(:filter_records) do
          count_filter = index_page.filters.filter(:routing_tag_ids_count)
          count_filter.fill_in(with: 1)
          index_page.filters.filter(:routing_tag_ids_covers).select_option(specific_tag.name)
          expect(count_filter).to have_value(1)
          within(index_page.filters.root_element) do
            expect(page).to have_field_tom_select('ROUTING TAG IDS COVERS', with: specific_tag.name, exact: false)
          end
        end
        let!(:specific_tag) { tags.first }
        let!(:dialpeers_with_one_tag) { create :dialpeer, routing_tag_ids: [specific_tag.id] }

        it 'should return only dialpeers with specific tag' do
          subject

          expect(index_page).to have_table
          expect(index_page.table).to have_rows count: 1
          expect(index_page.table.row(dialpeers_with_one_tag.id)).to have_cell(:routing_tags, text: specific_tag.name.upcase)
        end
      end

      context 'when there are no dialpeers wtih specified routing tags count' do
        let(:filter_records) do
          count_filter = index_page.filters.filter(:routing_tag_ids_count)
          count_filter.fill_in(with: tags.size + 1)
          expect(count_filter).to have_value(tags.size + 1)
        end

        it 'shouldn`t return any rows' do
          subject

          expect(index_page).to_not have_table
          expect(page).to have_text('No Dialpeers found')
        end
      end
    end
  end

  describe 'filter by initial rate' do
    let!(:dialpeer_one) { create :dialpeer, initial_rate: 1 }
    let!(:dialpeer_two) { create :dialpeer, initial_rate: 2 }
    let!(:dialpeer_three) { create :dialpeer, initial_rate: 3 }

    let(:filter_records) do
      rate_filter = index_page.filters.filter(:initial_rate)
      rate_filter.fill_in(with: initial_rate_value)
      expect(rate_filter).to have_value(initial_rate_value)
    end

    let(:initial_rate_value) { 1 }

    it 'should be return one dialpeer' do
      subject

      expect(index_page).to have_table
      expect(index_page.table).to have_rows count: 1
      expect(index_page.table).to have_row_with :id, dialpeer_one.id.to_s
    end
  end

  describe 'filter by next rate' do
    let!(:dialpeer_one) { create :dialpeer, next_rate: 1 }
    let!(:dialpeer_two) { create :dialpeer, next_rate: 2 }
    let!(:dialpeer_three) { create :dialpeer, next_rate: 3 }

    let(:filter_records) do
      rate_filter = index_page.filters.filter(:next_rate)
      rate_filter.fill_in(with: next_rate_value)
      expect(rate_filter).to have_value(next_rate_value)
    end

    let(:next_rate_value) { 1 }

    it 'should be return one dialpeer' do
      subject

      expect(index_page).to have_table
      expect(index_page.table).to have_rows count: 1
      expect(index_page.table).to have_row_with :id, dialpeer_one.id.to_s
    end
  end

  describe 'filter by connect fee' do
    let!(:dialpeer_one) { create :dialpeer, connect_fee: 1 }
    let!(:dialpeer_two) { create :dialpeer, connect_fee: 2 }
    let!(:dialpeer_three) { create :dialpeer, connect_fee: 3 }

    let(:filter_records) do
      rate_filter = index_page.filters.filter(:connect_fee)
      rate_filter.fill_in(with: connect_fee_value)
      expect(rate_filter).to have_value(connect_fee_value)
    end

    let(:connect_fee_value) { 1 }

    it 'should be return one dialpeer' do
      subject

      expect(index_page).to have_table
      expect(index_page.table).to have_rows count: 1
      expect(index_page.table).to have_row_with :id, dialpeer_one.id.to_s
    end
  end

  describe 'filter by network type' do
    let(:filter_records) do
      index_page.filters.filter(:network_type_id).select_option(network_type.name)
    end

    let!(:network_type) { FactoryBot.create(:network_type) }
    let!(:network) { FactoryBot.create(:network, network_type:) }
    let!(:network_prefix) { FactoryBot.create(:network_prefix, prefix: '892715892', network:) }
    let!(:record) { FactoryBot.create(:dialpeer, prefix: '892715892') }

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
