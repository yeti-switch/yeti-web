# frozen_string_literal: true

RSpec.describe 'Index Reports Custom Cdr Schedulers', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::CustomCdrSchedulersIndexPage.new }

  it 'n+1 checks' do
    custom_cdr_schedulers = create_list(:custom_cdr_scheduler, 2, :filled)
    visit custom_cdr_schedulers_path
    custom_cdr_schedulers.each do |custom_cdr_scheduler|
      expect(index_page.table.row(custom_cdr_scheduler.id)).to have_cell(:id, exact_text: custom_cdr_scheduler.id.to_s)
    end
  end
end
