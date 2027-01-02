# frozen_string_literal: true

RSpec.describe 'Create new Interval Cdr Scheduler', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::IntervalCdrSchedulersFormPage.new }

  before do
    visit new_interval_cdr_scheduler_path

    form_page.form.field(:period).fill('Hourly')
    form_page.form.field(:interval_length).fill('10 Min')
    form_page.form.field(:aggregation_function).fill('Count')
    form_page.form.field(:aggregate_by).fill('destination_fee')
  end

  it 'creates record' do
    subject
    record = Report::IntervalCdrScheduler.last
    expect(record).to be_present
    expect(record).to have_attributes(
      aggregator_id: Report::IntervalAggregator.find_by!(name: 'Count').id,
      period_id: Report::SchedulerPeriod.find_by!(name: 'Hourly').id,
      aggregate_by: 'destination_fee',
      interval_length: 10,
      send_to: [],
      group_by: [],
      filters: Report::CdrFilters.new
    )
  end

  include_examples :changes_records_qty_of, Report::IntervalCdrScheduler, by: 1
  include_examples :shows_flash_message, :notice, 'Interval cdr scheduler was successfully created.'
end
