# frozen_string_literal: true

RSpec.describe 'Create new Destination Next Rate', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::DestinationNextRatesFormPage.new }

  let!(:rate_group) { FactoryBot.create(:rate_group) }
  let!(:destination) { FactoryBot.create(:destination, rate_group: rate_group) }
  before do
    FactoryBot.create(:destination, rate_group: rate_group)
    visit new_destination_destination_next_rate_path(destination.id)

    form_page.form.field(:apply_time).fill('2019-01-01 01:00')
    form_page.form.field(:initial_interval).fill('60')
    form_page.form.field(:next_interval).fill('120')
    form_page.form.field(:initial_rate).fill('0.1')
    form_page.form.field(:next_rate).fill('0.2')
    form_page.form.field(:connect_fee).fill('0.3')
  end

  it 'creates record' do
    subject
    record = Routing::DestinationNextRate.last
    expect(record).to be_present
    expect(record).to have_attributes(
      destination_id: destination.id,
      initial_interval: 60,
      next_interval: 120,
      initial_rate: 0.1,
      next_rate: 0.2,
      connect_fee: 0.3,
      apply_time: Time.zone.parse('2019-01-01 01:00:00')
    )
  end

  include_examples :changes_records_qty_of, Routing::DestinationNextRate, by: 1
  include_examples :shows_flash_message, :notice, 'Destination next rate was successfully created.'
end
