# frozen_string_literal: true

RSpec.describe 'Routing Tag Detection Rule Imports', type: :feature do
  subject { visit routing_tag_detection_rule_imports_path }

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::RoutingTagDetectionRuleImportsIndexPage.new }

  context 'with imports' do
    let!(:importing_routing_tag_detection_rule) { FactoryBot.create(:importing_routing_tag_detection_rule, src_prefix: '111', dst_prefix: '222') }

    it 'should have table with items' do
      subject
      expect(index_page).to have_table
      row = index_page.table.row(importing_routing_tag_detection_rule.id)
      expect(row).to have_cell(:routing_tags, exact_text: '')
      expect(row).to have_cell(:src_area, text: 'any')
      expect(row).to have_cell(:src_area, text: 'any')
      expect(row).to have_cell(:src_prefix, text: '111')
      expect(row).to have_cell(:dst_prefix, text: '222')
      expect(row).to have_cell(:tag_action, text: 'Clear tags')
      expect(row).to have_cell(:tag_action_value, exact_text: '')
    end
  end

  context 'without imports' do
    it 'shouldn`t have table with items' do
      subject
      expect(index_page).to have_no_table
      expect(index_page).to have_blank_slate(text: 'There are no Routing Tag Detection Rule Imports yet.')
    end
  end
end
