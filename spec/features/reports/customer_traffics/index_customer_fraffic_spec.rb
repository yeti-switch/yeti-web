# frozen_string_literal: true

RSpec.describe 'Index Reports Customer Traffics', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::CustomerTrafficsIndexPage.new }

  it 'n+1 checks' do
    customer_traffics = create_list(:customer_traffic, 2)
    visit customer_traffics_path
    customer_traffics.each do |customer_traffic|
      expect(index_page.table.row(customer_traffic.id)).to have_cell(:id, exact_text: customer_traffic.id.to_s)
    end
  end
end
