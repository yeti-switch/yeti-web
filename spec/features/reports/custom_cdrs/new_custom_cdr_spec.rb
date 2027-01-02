# frozen_string_literal: true

RSpec.describe 'Create new Custom Cdr', type: :feature, js: true do
  subject do
    visit new_custom_cdr_path
    fill_form!
    submit_form!
  end

  shared_examples :creates_custom_cdr_report do
    it 'creates custom cdr report' do
      expect(CreateReport::CustomCdr).to receive(:call).with(expected_service_params).and_call_original
      expect {
        subject
        expect(form_page.flashes).to have_flash(:notice, 'Custom cdr report was successfully created.')
      }.to change { Report::CustomCdr.count }.by(1)
      record = Report::CustomCdr.last!
      expect(page).to have_current_path custom_cdrs_path
      expect(index_page.table.row(record.id)).to have_cell(:id, exact_text: record.id.to_s)
    end
  end

  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::CustomCdrsFormPage.new }
  let(:index_page) { ActiveAdminPages::CustomCdrsIndexPage.new }
  let!(:customer) { FactoryBot.create(:customer) }
  let!(:contact) { FactoryBot.create(:contact, contractor: customer) }

  let(:submit_form!) { form_page.form.submit }
  let(:fill_form!) do
    fill_in_tom_select 'Group by', with: 'customer_id', no_search: true
    find_tom_select('Group by').click # closes tom select
    fill_in_tom_select 'Group by', with: 'rateplan_id', no_search: true
    fill_in_date_time 'Date start', with: '2019-01-01 00:00:00'
    fill_in_date_time 'Date end', with: '2019-02-01 01:00:00'
  end
  let(:expected_service_params) do
    {
      date_start: Time.zone.parse('2019-01-01 00:00:00'),
      date_end: Time.zone.parse('2019-02-01 01:00:00'),
      group_by: %w[customer_id rateplan_id],
      filters: Report::CdrFilters.new,
      customer: nil,
      send_to: nil
    }
  end

  include_examples :creates_custom_cdr_report

  context 'with set range date_start date_end' do
    let(:fill_form!) do
      fill_in_tom_select 'Group by', with: 'customer_id', no_search: true
      within(form_page.form.root_element) { click_link 'Set range' }
      within('.block_timerange') { click_on_text 'This Month' } # no page object for the datetime preset range block
    end
    let(:expected_service_params) do
      {
        date_start: Time.zone.now.beginning_of_month,
        date_end: Time.zone.now.next_month.beginning_of_month,
        group_by: %w[customer_id],
        filters: Report::CdrFilters.new,
        customer: nil,
        send_to: nil
      }
    end

    include_examples :creates_custom_cdr_report
  end

  context 'with customer' do
    let(:fill_form!) do
      super()
      fill_in_tom_select 'Customer', with: customer.name, search: true
    end
    let(:expected_service_params) do
      super().merge customer: customer
    end

    include_examples :creates_custom_cdr_report
  end

  context 'with send_to' do
    let(:fill_form!) do
      super()
      fill_in_tom_select 'Send to', with: contact.display_name, multiple: true
    end
    let(:expected_service_params) do
      super().merge send_to: [contact.id]
    end

    include_examples :creates_custom_cdr_report
  end

  context 'with filters' do
    let(:fill_form!) do
      add_cdr_filter 'Dialpeer ID', with: '123'
      add_cdr_filter 'Src prefix in', operator: 'starts with', with: '380'
      add_cdr_filter 'Success', option: 'No'
      add_cdr_filter 'Duration', with: '10'
      find('.cdr-filter-chip', text: 'Duration').click_button('×')
      super()
    end
    let(:expected_service_params) do
      super().merge filters: Report::CdrFilters.new(dialpeer_id_eq: 123, src_prefix_in_start: '380', success_eq: false)
    end

    include_examples :creates_custom_cdr_report
  end

  context 'with empty form' do
    let(:fill_form!) { nil }

    it 'does not create report' do
      subject
      expect(form_page.form).to have_exact_semantic_errors(
        "Date start can't be blank",
        "Date end can't be blank",
        "Group by can't be blank"
      )
    end
  end
end
