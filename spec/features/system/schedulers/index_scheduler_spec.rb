# frozen_string_literal: true

RSpec.describe 'Index Schedulers', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::SchedulersIndexPage.new }

  it 'n+1 checks' do
    ss = create_list(:scheduler, 4)
    visit system_schedulers_path
    ss.each do |s|
      expect(index_page.table.row(s.id)).to have_cell(:id, exact_text: s.id.to_s)
    end
  end
end
