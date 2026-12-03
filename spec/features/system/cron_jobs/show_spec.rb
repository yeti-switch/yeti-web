# frozen_string_literal: true

RSpec.describe 'Cron Job show', js: true do
  subject do
    visit cron_job_path(record.id)
  end

  include_context :login_as_admin
  let(:show_page) { ActiveAdminPages::CronJobsShowPage.new }

  let!(:record) do
    CronJobInfo.take!
  end

  context 'with empty cron job info' do
    it 'renders show page correctly' do
      subject
      expect(show_page.attributes_table).to have_row(:name, exact_text: record.name)
      expect(show_page.attributes_table).to have_row(:last_success, exact_text: 'EMPTY')
      expect(show_page.attributes_table).to have_row(:last_run_at, exact_text: 'EMPTY') # last_run_at.strftime('%F %T')
      expect(show_page.attributes_table).to have_row(:last_duration, exact_text: 'EMPTY')
      expect(show_page.attributes_table).to have_row(:cron_line, exact_text: record.handler_class.cron_line)
      expect(show_page.panel('Last Exception').body).to have_text('', exact: true)
    end
  end

  context 'with success cron job info' do
    before do
      record.update!(last_run_at: Time.zone.now, last_duration: 123.456)
    end

    it 'renders show page correctly' do
      subject
      expect(show_page.attributes_table).to have_row(:name, exact_text: record.name)
      expect(show_page.attributes_table).to have_row(:last_success, exact_text: 'YES')
      expect(show_page.attributes_table).to have_row(:last_run_at, exact_text: record.last_run_at.strftime('%F %T'))
      expect(show_page.attributes_table).to have_row(:last_duration, exact_text: record.last_duration.to_s)
      expect(show_page.attributes_table).to have_row(:cron_line, exact_text: record.handler_class.cron_line)
      expect(show_page.panel('Last Exception').body).to have_text('', exact: true)
    end
  end

  context 'with failed cron job info' do
    before do
      record.update!(last_run_at: 1.minute.ago, last_duration: 0.01, last_exception: 'some error')
    end

    it 'renders show page correctly' do
      subject
      expect(show_page.attributes_table).to have_row(:name, exact_text: record.name)
      expect(show_page.attributes_table).to have_row(:last_success, exact_text: 'NO')
      expect(show_page.attributes_table).to have_row(:last_run_at, exact_text: record.last_run_at.strftime('%F %T'))
      expect(show_page.attributes_table).to have_row(:last_duration, exact_text: record.last_duration.to_s)
      expect(show_page.attributes_table).to have_row(:cron_line, exact_text: record.handler_class.cron_line)
      expect(show_page.panel('Last Exception').body).to have_text('some error', exact: true)
    end
  end

  context 'with every cron job info' do
    let(:record) { CronJobInfo.find_by!(name: 'PrometheusCustomerAuthStats') }

    before do
      record.update!(last_run_at: Time.zone.now, last_duration: 123.456)
    end

    it 'renders show page correctly' do
      subject
      expect(show_page.attributes_table).to have_row(:name, exact_text: record.name)
      expect(show_page.attributes_table).to have_row(:last_success, exact_text: 'YES')
      expect(show_page.attributes_table).to have_row(:last_run_at, exact_text: record.last_run_at.strftime('%F %T'))
      expect(show_page.attributes_table).to have_row(:last_duration, exact_text: record.last_duration.to_s)
      expect(show_page.attributes_table).to have_row(:cron_line, exact_text: "every #{record.handler_class.every_interval}")
      expect(show_page.panel('Last Exception').body).to have_text('', exact: true)
    end
  end
end
