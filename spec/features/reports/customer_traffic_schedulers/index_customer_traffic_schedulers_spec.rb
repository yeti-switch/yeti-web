# frozen_string_literal: true

RSpec.describe 'Index Reports Customer Traffic Schedulers', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::CustomerTrafficSchedulersIndexPage.new }

  it 'n+1 checks' do
    customer_traffic_schedulers = create_list(:customer_traffic_scheduler, 2)
    visit customer_traffic_schedulers_path
    customer_traffic_schedulers.each do |traffic_scheduler|
      expect(index_page.table.row(traffic_scheduler.id)).to have_cell(:id, exact_text: traffic_scheduler.id.to_s)
    end
  end
end
