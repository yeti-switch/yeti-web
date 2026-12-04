# frozen_string_literal: true

RSpec.describe 'Index System Background Tasks', type: :feature do
  subject do
    visit background_tasks_path
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::BackgroundTasksIndexPage.new }

  let!(:importing_task) do
    allow(GuiConfig).to receive(:import_max_threads).and_return(1)
    Importing::ImportingDelayedJob.create_jobs(Importing::Rateplan, controller_info: { ip: '127.0.0.1' })
    BackgroundTask.last!
  end

  let!(:background_tasks) do
    klasses = [
      Worker::CdrExportJob,
      Worker::FillInvoiceJob,
      Worker::PingCallbackUrlJob,
      Worker::RemoveCdrExportFileJob,
      Worker::SendEmailLogJob,
      Worker::CustomCdrReportJob,
      Worker::GenerateReportDataJob
    ]
    active_jobs = with_dj_queue_adapter(*klasses) do
      [
        Worker::CdrExportJob.perform_later(123),
        Worker::FillInvoiceJob.perform_later(123),
        Worker::PingCallbackUrlJob.perform_later('example.com', {}),
        Worker::RemoveCdrExportFileJob.perform_later(123),
        Worker::SendEmailLogJob.perform_later(123),
        Worker::CustomCdrReportJob.perform_later(123),
        Worker::GenerateReportDataJob.perform_later('QweAsd', 123)
      ]
    end
    delayed_job_ids = active_jobs.map(&:provider_job_id)
    BackgroundTask.find(*delayed_job_ids)
  end

  it 'n+1 checks' do
    subject
    background_tasks.each do |background_task|
      expect(index_page.table.row(background_task.id)).to have_cell(:id, exact_text: background_task.id.to_s)
    end
    expect(index_page.table.row(importing_task.id)).to have_cell(:id, exact_text: importing_task.id.to_s)
  end
end
