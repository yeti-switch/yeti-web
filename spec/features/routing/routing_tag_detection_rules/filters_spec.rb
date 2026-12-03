# frozen_string_literal: true

RSpec.describe 'Filter Routing Tag detection rule records', :js do
  subject do
    visit routing_routing_tag_detection_rules_path
    filter_records
    index_page.filters.submit
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::RoutingTagDetectionRulesIndexPage.new }

  let!(:routing_tag_detection_rule_list) { create_list :routing_tag_detection_rule, 2 }

  describe 'Filter by routing tags' do
    let(:filter_records) do
      contains_filter = index_page.filters.filter(:routing_tag_ids_array_contains)
      contains_filter.select_option(tags.first.name)
      contains_filter.select_option(tags.second.name)
      within(index_page.filters.root_element) do
        expect(page).to have_field_tom_select('ROUTING TAG IDS CONTAINS', with: tags.first.name, exact: false)
        expect(page).to have_field_tom_select('ROUTING TAG IDS CONTAINS', with: tags.second.name, exact: false)
      end
    end

    context '"ROUTING TAG IDS CONTAINS"' do
      let(:tags) { create_list(:routing_tag, 2) }

      let!(:routing_tag_contains) { create :routing_tag_detection_rule, routing_tag_ids: [tags.first.id, tags.second.id] }

      it 'returns record with routing_tags only' do
        subject

        expect(index_page).to have_table
        expect(index_page.table).to have_rows count: 1
        expect(index_page.table).to have_row_with :id, routing_tag_contains.id.to_s
      end
    end
  end
end
