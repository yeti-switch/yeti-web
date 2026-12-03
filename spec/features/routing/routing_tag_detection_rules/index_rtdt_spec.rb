# frozen_string_literal: true

RSpec.describe 'Index Routing Tag Detection Rules', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    routing_tag_detection_rules = create_list(:routing_tag_detection_rule, 2, :filled)
    visit routing_routing_tag_detection_rules_path
    index_page = ActiveAdminPages::RoutingTagDetectionRulesIndexPage.new
    routing_tag_detection_rules.each do |routing_tag_detection_rule|
      expect(index_page.table.row(routing_tag_detection_rule.id)).to have_cell(:id, exact_text: routing_tag_detection_rule.id.to_s)
    end
  end
end
