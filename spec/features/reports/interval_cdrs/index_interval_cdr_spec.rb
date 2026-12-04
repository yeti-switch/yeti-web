# frozen_string_literal: true

RSpec.describe 'Index Reports Interval cdr', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::IntervalCdrsIndexPage.new }

  it 'n+1 checks' do
    interval_cdrs = create_list(:interval_cdr, 2)
    visit report_interval_cdrs_path
    interval_cdrs.each do |interval_cdr|
      expect(index_page.table.row(interval_cdr.id)).to have_cell(:id, exact_text: interval_cdr.id.to_s)
    end
  end
end
