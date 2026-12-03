# frozen_string_literal: true

RSpec.describe 'Index DNS Records', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::DnsRecordsIndexPage.new }

  it 'n+1 checks' do
    l = create_list(:dns_record, 2)
    visit equipment_dns_records_path
    l.each do |d|
      expect(index_page.table.row(d.id)).to have_cell(:id, exact_text: d.id.to_s)
    end
  end
end
