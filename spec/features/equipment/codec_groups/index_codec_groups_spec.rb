# frozen_string_literal: true

RSpec.describe 'Index Codec Groups', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::CodecGroupsIndexPage.new }

  it 'n+1 checks' do
    codec_groups = create_list(:codec_group, 2)
    visit codec_groups_path
    codec_groups.each do |codec_group|
      expect(index_page.table.row(codec_group.id)).to have_cell(:id, exact_text: codec_group.id.to_s)
    end
  end
end
