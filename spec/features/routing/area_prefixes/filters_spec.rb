# frozen_string_literal: true

RSpec.describe 'Filtering the Area Prefix records', type: :feature do
  include_context :login_as_admin

  subject do
    visit routing_area_prefixes_path
    filter_area_prefix_records
    index_page.filters.submit
  end

  let(:index_page) { ActiveAdminPages::AreaPrefixesIndexPage.new }

  let(:filter_value) { nil }

  context 'filter by :prefix_covers' do
    let(:area) { FactoryBot.create(:area) }
    let!(:area_prefixes) {
      [
        FactoryBot.create(:area_prefix, area: area, prefix: '12'),
        FactoryBot.create(:area_prefix, area: area, prefix: '1234'),
        FactoryBot.create(:area_prefix, area: area, prefix: '123456')
      ]
    }

    let(:filter_area_prefix_records) do
      index_page.filters.filter(:prefix_covers).fill_in(with: filter_value)
    end

    context 'when filtering by value 1' do
      let(:filter_value) { '1' }

      it 'should not return any records' do
        subject
        expect(index_page).to have_no_table
        expect(index_page).to have_blank_slate
      end
    end

    context 'when filtering by value 12' do
      let(:filter_value) { '12' }

      it 'should filtered records by covered prefix with 12' do
        subject
        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: 1)
        area_prefixes.take(1).each do |area_prefix|
          row = index_page.table.row(area_prefix.id)
          expect(row).to have_cell(:id, text: area_prefix.id.to_s)
          expect(row).to have_cell(:prefix, text: area_prefix.prefix)
        end
      end
    end

    context 'when filtering by value 1234' do
      let(:filter_value) { '1234' }

      it 'should filtered records by covered prefix with 1234' do
        subject
        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: 2)
        area_prefixes.take(2).each do |area_prefix|
          row = index_page.table.row(area_prefix.id)
          expect(row).to have_cell(:id, text: area_prefix.id.to_s)
          expect(row).to have_cell(:prefix, text: area_prefix.prefix)
        end
      end
    end

    context 'when filtering by value 123456' do
      let(:filter_value) { '123456' }

      it 'should filtered records by covered prefix with 123456' do
        subject
        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: 3)
        area_prefixes.each do |area_prefix|
          row = index_page.table.row(area_prefix.id)
          expect(row).to have_cell(:id, text: area_prefix.id.to_s)
          expect(row).to have_cell(:prefix, text: area_prefix.prefix)
        end
      end
    end

    context 'when filtering by value 123456789' do
      let(:filter_value) { '123456789' }

      it 'should filtered records by covered prefix with 123456789' do
        subject
        expect(index_page).to have_table
        expect(index_page.table).to have_rows(count: 3)
        area_prefixes.each do |area_prefix|
          row = index_page.table.row(area_prefix.id)
          expect(row).to have_cell(:id, text: area_prefix.id.to_s)
          expect(row).to have_cell(:prefix, text: area_prefix.prefix)
        end
      end
    end
  end
end
