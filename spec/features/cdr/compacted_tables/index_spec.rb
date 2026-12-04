# frozen_string_literal: true

RSpec.describe 'Compacted Tables Index', :js do
  include_context :login_as_admin

  subject { visit compacted_tables_path }

  let(:index_page) { ActiveAdminPages::CompactedTablesIndexPage.new }

  let!(:cdr_compacted_tables) do
    FactoryBot.create_list(:cdr_compacted_table, 3)
  end

  it 'should render filter page properly' do
    subject

    cdr_compacted_tables.each do |table|
      expect(index_page.table.row(table.id)).to have_cell(:table_name, exact_text: table.table_name)
      expect(index_page.table.row(table.id)).to have_cell(:created_at, exact_text: table.created_at.to_fs(:db))
    end
  end
end
