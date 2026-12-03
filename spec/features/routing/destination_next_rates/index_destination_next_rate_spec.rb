# frozen_string_literal: true

RSpec.describe 'Index Routing Destination Next Rates', type: :feature, js: true do
  include_context :login_as_admin

  subject { visit destination_next_rates_path }

  let(:index_page) { ActiveAdminPages::DestinationNextRatesIndexPage.new }

  let!(:next_rates) { FactoryBot.create_list(:destination_next_rate, 3) }

  it 'should render correct index page' do
    subject

    expect(index_page.table).to have_rows(count: next_rates.size)
    next_rates.each do |next_rate|
      row = index_page.table.row(next_rate.id)
      expect(row).to have_cell(:destination, exact_text: next_rate.destination.display_name)
      expect(row).to have_cell(:rate_group, exact_text: next_rate.destination.rate_group.display_name)
      expect(row).to have_cell(:applied, exact_text: 'NO')
      expect(row).to have_cell(:apply_time, exact_text: next_rate.apply_time.to_fs(:db))
      expect(row).to have_cell(:initial_rate, exact_text: next_rate.initial_rate.to_s)
      expect(row).to have_cell(:next_rate, exact_text: next_rate.next_rate.to_s)
      expect(row).to have_cell(:initial_interval, exact_text: next_rate.initial_interval.to_s)
      expect(row).to have_cell(:next_interval, exact_text: next_rate.next_interval.to_s)
      expect(row).to have_cell(:connect_fee, exact_text: next_rate.connect_fee.to_s)
      expect(row).to have_cell(:created_at, exact_text: next_rate.created_at.to_fs(:db))
      expect(row).to have_cell(:updated_at, exact_text: next_rate.updated_at.to_fs(:db))
      expect(row).to have_cell(:external_id, exact_text: '')
    end
  end

  describe 'filters' do
    subject do
      super()

      filtering!
      index_page.filters.submit
    end

    context 'by Rate Group' do
      let(:filtering!) do
        within(index_page.filters.root_element) do
          fill_in_tom_select 'RATE GROUP', with: rate_group.name
        end
      end

      let(:record) { next_rates[0] }
      let(:rate_group) { record.destination.rate_group }

      it 'should render only filtered record' do
        subject

        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table.row(record.id)).to have_cell(:rate_group, exact_text: rate_group.display_name)

        within(index_page.filters.root_element) do
          expect(page).to have_field_tom_select('RATE GROUP', with: rate_group.display_name)
        end
      end
    end

    context 'by Destination' do
      let(:filtering!) do
        index_page.filters.filter(:destination_prefix).fill_in(with: filter_value, predicate: filter_type)
      end

      let(:filter_type) { ransack_predicate_label(:cont) }
      let!(:destination) { FactoryBot.create(:destination, prefix: '12385643584') }
      let!(:record) { FactoryBot.create(:destination_next_rate, destination:) }
      let(:filter_value) { '85643' }

      it 'should render only filtered record' do
        subject

        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table.row(record.id)).to have_cell(:destination, exact_text: destination.display_name)

        expect(index_page.filters.filter(:destination_prefix)).to have_value(filter_value)
      end

      context 'when filter_type Equals' do
        let(:filter_type) { ransack_predicate_label(:eq) }
        let(:filter_value) { '12385643584' }

        it 'should render only filtered record' do
          subject

          expect(index_page.table).to have_rows(count: 1)
          expect(index_page.table.row(record.id)).to have_cell(:destination, exact_text: destination.display_name)

          expect(index_page.filters.filter(:destination_prefix)).to have_value(filter_value)
        end
      end

      context 'when filter_type Starts' do
        let(:filter_type) { ransack_predicate_label(:start) }
        let(:filter_value) { '1238564' }

        it 'should render only filtered record' do
          subject

          expect(index_page.table).to have_rows(count: 1)
          expect(index_page.table.row(record.id)).to have_cell(:destination, exact_text: destination.display_name)

          expect(index_page.filters.filter(:destination_prefix)).to have_value(filter_value)
        end
      end

      context 'when filter_type Ends' do
        let(:filter_type) { ransack_predicate_label(:end) }
        let(:filter_value) { '43584' }

        it 'should render only filtered record' do
          subject

          expect(index_page.table).to have_rows(count: 1)
          expect(index_page.table.row(record.id)).to have_cell(:destination, exact_text: destination.display_name)

          expect(index_page.filters.filter(:destination_prefix)).to have_value(filter_value)
        end
      end
    end
  end

  describe 'batch actions' do
    subject do
      super()

      select_records!
      index_page.batch_actions.apply(batch_action_name)
    end

    context 'Delete' do
      let(:select_records!) do
        next_rates.each do |next_rate|
          index_page.table.row(next_rate.id).select
        end
      end
      let(:batch_action_name) { 'Delete Selected' }
      let(:expected_next_rate_ids) { next_rates.map { |n_r| n_r.id.to_s } }

      let!(:ignored_next_rates) { FactoryBot.create_list(:destination_next_rate, 3) }

      it 'should remove selected next rates' do
        expect(DestinationNextRate::BulkDelete).to receive(:call)
          .with(next_rate_ids: match_array(expected_next_rate_ids))
          .and_call_original

        expect do
          subject

          expect(index_page.flashes).to have_flash(:notice, 'Selected Destination Next Rates Destroyed!')
        end.to change { Routing::DestinationNextRate.count }.by(-next_rates.size)

        expect(Routing::DestinationNextRate.where(id: next_rates.pluck(:id))).not_to be_exists
        expect(Routing::DestinationNextRate.where(id: ignored_next_rates.pluck(:id))).to be_exists
      end
    end
  end
end
