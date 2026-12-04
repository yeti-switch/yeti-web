# frozen_string_literal: true

RSpec.describe 'Index Nodes', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::NodesIndexPage.new }

  it 'n+1 checks' do
    nodes = create_list(:node, 2, :filled)
    visit nodes_path
    nodes.each do |node|
      expect(index_page.table.row(node.id)).to have_cell(:id, exact_text: node.id.to_s)
    end
  end
end
