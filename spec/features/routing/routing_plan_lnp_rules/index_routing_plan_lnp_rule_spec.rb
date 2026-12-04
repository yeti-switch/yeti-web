# frozen_string_literal: true

RSpec.describe 'Index Routing Plan Lnp Rules', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    lnp_routing_plan_lnp_rules = create_list(:lnp_routing_plan_lnp_rule, 2)
    visit lnp_routing_plan_lnp_rules_path
    index_page = ActiveAdminPages::RoutingPlanLnpRulesIndexPage.new
    lnp_routing_plan_lnp_rules.each do |lnp_routing_plan_lnp_rule|
      expect(index_page.table.row(lnp_routing_plan_lnp_rule.id)).to have_cell(:id, exact_text: lnp_routing_plan_lnp_rule.id.to_s)
    end
  end
end
