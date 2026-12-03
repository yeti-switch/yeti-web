# frozen_string_literal: true

RSpec.describe 'Filter Contractors by uuid', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::ContractorsIndexPage.new }
  let(:show_page) { ActiveAdminPages::ContractorsShowPage.new }

  let!(:wanted) { create(:customer) }
  let!(:other) { create(:customer) }

  it 'shows the uuid on the index' do
    visit contractors_path

    expect(page).to have_content(wanted.uuid)
    expect(page).to have_content(other.uuid)
  end

  it 'narrows the index to the contractor behind a uuid' do
    visit contractors_path(q: { uuid_eq: wanted.uuid })

    expect(index_page.table).to have_row(wanted.id)
    expect(index_page.table.row(wanted.id)).to have_cell(:id, exact_text: wanted.id.to_s)
    expect(index_page.table).to have_no_row(other.id)
  end

  it 'returns nothing for a uuid nobody holds' do
    visit contractors_path(q: { uuid_eq: SecureRandom.uuid })

    expect(index_page).to have_blank_slate
    expect(index_page).to have_no_table
  end

  it 'keeps the other filters alongside the uuid filter' do
    visit contractors_path

    expect(page).to have_field('q[uuid_eq]')
    expect(page).to have_field('q[name_cont]')
  end

  it 'shows the uuid directly after the id on the show page' do
    visit contractor_path(wanted)

    # no page object for the order of the attributes rows
    rows = show_page.attributes_table.root_element.all(:active_admin, :attributes_table_rows)
    labels = rows.map { |row| row.find('th').text }
    expect(labels.first(2)).to eq(%w[Id Uuid])
    expect(page).to have_content(wanted.uuid)
  end
end
