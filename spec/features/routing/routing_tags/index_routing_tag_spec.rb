# frozen_string_literal: true

RSpec.describe 'Index Routing Routing Tag', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    routing_routing_tags = create_list(:routing_tag, 2)
    visit routing_routing_tags_path
    index_page = ActiveAdminPages::RoutingTagsIndexPage.new
    routing_routing_tags.each do |routing_routing_tag|
      expect(index_page.table.row(routing_routing_tag.id)).to have_cell(:id, exact_text: routing_routing_tag.id.to_s)
    end
  end
end
