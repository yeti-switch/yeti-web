# frozen_string_literal: true

RSpec.describe 'Cron Jobs index', js: true do
  subject do
    visit cron_jobs_path
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::CronJobsIndexPage.new }

  let!(:jobs) do
    CronJobInfo.all.to_a
  end
  let(:success_job) do
    jobs.first
  end
  let(:failed_job) do
    jobs.second
  end
  let(:empty_jobs) do
    jobs - [success_job, failed_job]
  end
  let!(:every_job) do
    CronJobInfo.find_by!(name: 'PrometheusCustomerAuthStats')
  end
  before do
    success_job.update!(last_run_at: Time.zone.now, last_duration: 123.456)
    failed_job.update!(last_run_at: 1.minute.ago, last_duration: 0.01, last_exception: 'some error')
  end

  it 'renders index page correctly' do
    subject
    expect(index_page.table).to have_rows(count: jobs.count)
    empty_jobs.each do |job_info|
      row = index_page.table.row(job_info.id)
      expect(row).to have_cell(:name, exact_text: job_info.name)
      expect(row).to have_cell(:last_success, exact_text: '')
      expect(row).to have_cell(:last_run_at, exact_text: '')
      expect(row).to have_cell(:last_duration, exact_text: '')
      expect(row).to have_cell(:cron_line, exact_text: job_info.handler_class.cron_line)
    end
    row = index_page.table.row(success_job.id)
    expect(row).to have_cell(:name, exact_text: success_job.name)
    expect(row).to have_cell(:last_success, exact_text: 'YES')
    expect(row).to have_cell(:last_run_at, exact_text: success_job.last_run_at.strftime('%F %T'))
    expect(row).to have_cell(:last_duration, exact_text: success_job.last_duration.to_s)
    expect(row).to have_cell(:cron_line, exact_text: success_job.handler_class.cron_line)
    row = index_page.table.row(failed_job.id)
    expect(row).to have_cell(:name, exact_text: failed_job.name)
    expect(row).to have_cell(:last_success, exact_text: 'NO')
    expect(row).to have_cell(:last_run_at, exact_text: failed_job.last_run_at.strftime('%F %T'))
    expect(row).to have_cell(:last_duration, exact_text: failed_job.last_duration.to_s)
    expect(row).to have_cell(:cron_line, exact_text: failed_job.handler_class.cron_line)
    row = index_page.table.row(every_job.id)
    expect(row).to have_cell(:name, exact_text: every_job.name)
    expect(row).to have_cell(:last_success, exact_text: '')
    expect(row).to have_cell(:last_run_at, exact_text: '')
    expect(row).to have_cell(:last_duration, exact_text: '')
    expect(row).to have_cell(:cron_line, exact_text: "every #{every_job.handler_class.every_interval}")
  end
end
