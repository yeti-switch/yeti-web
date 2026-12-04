# frozen_string_literal: true

RSpec.describe 'Index Gateway Groups', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::GatewayGroupsIndexPage.new }

  it 'n+1 checks' do
    gateway_groups = create_list(:gateway_group, 2)
    visit gateway_groups_path
    gateway_groups.each do |gateway_group|
      expect(index_page.table.row(gateway_group.id)).to have_cell(:id, exact_text: gateway_group.id.to_s)
    end
  end
end
