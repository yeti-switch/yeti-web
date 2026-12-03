# frozen_string_literal: true

RSpec.describe 'Index Reports Interval Cdr Schedulers', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::IntervalCdrSchedulersIndexPage.new }

  it 'n+1 checks' do
    interval_cdr_schedulers = create_list(:interval_cdr_scheduler, 2)
    visit interval_cdr_schedulers_path
    interval_cdr_schedulers.each do |interval_cdr_scheduler|
      expect(index_page.table.row(interval_cdr_scheduler.id)).to have_cell(:id, exact_text: interval_cdr_scheduler.id.to_s)
    end
  end
end
