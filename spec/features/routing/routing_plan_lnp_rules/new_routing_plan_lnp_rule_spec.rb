# frozen_string_literal: true

RSpec.describe 'Create new Routing Plan Lnp Rule', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RoutingPlanLnpRulesFormPage.new }

  let!(:routing_plan) { FactoryBot.create(:routing_plan) }
  let!(:lnp_database) { FactoryBot.create(:lnp_database, :thinq) }
  before do
    FactoryBot.create(:routing_plan)
    FactoryBot.create(:lnp_database, :thinq)
    visit new_lnp_routing_plan_lnp_rule_path

    form_page.form.field(:routing_plan).fill(routing_plan.display_name)
    form_page.form.field(:database).fill(lnp_database.display_name)
  end

  it 'creates record' do
    subject
    record = Lnp::RoutingPlanLnpRule.last
    expect(record).to be_present
    expect(record).to have_attributes(
      routing_plan_id: routing_plan.id,
      database_id: lnp_database.id,
      dst_prefix: '',
      req_dst_rewrite_rule: '',
      req_dst_rewrite_result: '',
      lrn_rewrite_rule: '',
      lrn_rewrite_result: '',
      drop_call_on_error: false,
      rewrite_call_destination: false
    )
  end

  include_examples :changes_records_qty_of, Lnp::RoutingPlanLnpRule, by: 1
  include_examples :shows_flash_message, :notice, 'Routing plan lnp rule was successfully created.'
end
