# frozen_string_literal: true

RSpec.describe 'Create new Routing Tag Detection Rule', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RoutingTagDetectionRulesFormPage.new }

  before do
    visit new_routing_routing_tag_detection_rule_path
  end

  it 'creates record' do
    subject
    record = Routing::RoutingTagDetectionRule.last
    expect(record).to be_present
    expect(record).to have_attributes(
      dst_area_id: nil,
      src_area_id: nil,
      tag_action_id: nil,
      tag_action_value: [],
      routing_tag_ids: [],
      routing_tag_mode_id: Routing::RoutingTagMode::MODE_OR,
      src_prefix: '',
      dst_prefix: ''
    )
  end

  include_examples :changes_records_qty_of, Routing::RoutingTagDetectionRule, by: 1
  include_examples :shows_flash_message, :notice, 'Routing tag detection rule was successfully created.'

  context 'with src_prefix and dst_prefix' do
    before do
      form_page.form.field(:src_prefix).fill('123')
      form_page.form.field(:dst_prefix).fill('456')
    end

    it 'creates record' do
      subject
      record = Routing::RoutingTagDetectionRule.last
      expect(record).to be_present
      expect(record).to have_attributes(
        dst_area_id: nil,
        src_area_id: nil,
        tag_action_id: nil,
        tag_action_value: [],
        routing_tag_ids: [],
        routing_tag_mode_id: Routing::RoutingTagMode::MODE_OR,
        src_prefix: '123',
        dst_prefix: '456'
      )
    end

    include_examples :changes_records_qty_of, Routing::RoutingTagDetectionRule, by: 1
    include_examples :shows_flash_message, :notice, 'Routing tag detection rule was successfully created.'
  end
end
