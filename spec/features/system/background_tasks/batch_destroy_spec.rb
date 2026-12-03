# frozen_string_literal: true

RSpec.describe 'Batch Destroy System Background Tasks', type: :feature, js: true do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::BackgroundTasksIndexPage.new }

  let!(:records) { FactoryBot.create_list(:background_task, 3) }

  subject do
    visit background_tasks_path
    index_page.batch_actions.select_all
    index_page.batch_actions.apply('Delete Selected')
  end

  it 'selected records should be destroyed' do
    expect do
      subject

      expect(index_page.flashes).to have_flash(:notice, 'Selected Background Tasks deleted')
    end.to change { BackgroundTask.count }.by(-records.size)
  end
end
