# frozen_string_literal: true

RSpec.describe 'Apply Unique Columns Import Contractors', type: :feature, js: true do
  subject do
    index_page.action_items.click('Apply unique columns')
    index_page.modal_dialog.confirm
    expect(page).to have_current_path(importing_contractors_path)
  end

  include_context :login_as_admin
  let(:contractors_index_page) { ActiveAdminPages::ContractorsIndexPage.new }
  let(:index_page) { ActiveAdminPages::ContractorImportsIndexPage.new }
  let!(:smtp_connection) { create(:smtp_connection, name: 'test_smtp_conn') }
  before { create_list(:vendor, 2) }

  let!(:import_contractor_1) do
    create :importing_contractor,
           name: 'c1',
           customer: true,
           smtp_connection: smtp_connection,
           smtp_connection_name: smtp_connection.name
  end
  let!(:import_contractor_2) {
    create(:importing_contractor, name: 'c2', vendor: true, smtp_connection_name: '')
  }

  before do
    visit contractors_path
    contractors_index_page.action_items.click('Import Contractors')
    expect(page).to have_current_path(importing_contractors_path)
    expect(index_page.flashes).to have_flash(:notice, 'Please finish your previous import session.')
  end

  it 'changes import' do
    subject
    expect(index_page.flashes).to have_flash(:notice, 'Unique columns applied!')

    expect(index_page.table).to have_rows(count: 2)
    expect(index_page.table.rows.count { |row| row.has_cell?(:o_id, exact_text: '', wait: false) }).to eq(2)
    expect(index_page.table.rows.count { |row| row.has_cell?(:is_changed, exact_text: 'YES', wait: false) }).to eq(2)
  end

  it 'updates import contractors', :aggregate_failures do
    subject

    expect(import_contractor_1.reload).to have_attributes(
      o_id: nil,
      is_changed: true
    )

    expect(import_contractor_2.reload).to have_attributes(
      o_id: nil,
      is_changed: true
    )
  end

  context 'when matched to existing records and changed' do
    let!(:contractor_1) { create(:customer, name: import_contractor_1.name, smtp_connection: nil) }
    let!(:contractor_2) { create(:vendor, name: import_contractor_2.name, smtp_connection: nil, enabled: false) }

    it 'changes import' do
      subject
      expect(index_page.flashes).to have_flash(:notice, 'Unique columns applied!')

      expect(index_page.table).to have_rows(count: 2)
      expect(index_page.table.rows.count { |row| row.has_cell?(:o_id, exact_text: contractor_1.id.to_s, wait: false) }).to eq(1)
      expect(index_page.table.rows.count { |row| row.has_cell?(:o_id, exact_text: contractor_2.id.to_s, wait: false) }).to eq(1)
      expect(index_page.table.rows.count { |row| row.has_cell?(:is_changed, exact_text: 'YES', wait: false) }).to eq(2)
    end

    it 'updates import contractors', :aggregate_failures do
      subject

      expect(import_contractor_1.reload).to have_attributes(
        o_id: contractor_1.id,
        is_changed: true
      )

      expect(import_contractor_2.reload).to have_attributes(
        o_id: contractor_2.id,
        is_changed: true
      )
    end
  end

  context 'when matched to existing records but not changed' do
    let!(:contractor_1) { create(:customer, name: import_contractor_1.name, smtp_connection: smtp_connection) }
    let!(:contractor_2) { create(:vendor, name: import_contractor_2.name, smtp_connection_id: nil) }

    it 'changes import' do
      subject
      expect(index_page.flashes).to have_flash(:notice, 'Unique columns applied!')

      expect(index_page.table).to have_rows(count: 2)
      expect(index_page.table.rows.count { |row| row.has_cell?(:o_id, exact_text: contractor_1.id.to_s, wait: false) }).to eq(1)
      expect(index_page.table.rows.count { |row| row.has_cell?(:o_id, exact_text: contractor_2.id.to_s, wait: false) }).to eq(1)
      expect(index_page.table.rows.count { |row| row.has_cell?(:is_changed, exact_text: 'NO', wait: false) }).to eq(2)
    end

    it 'updates import contractors', :aggregate_failures do
      subject

      expect(import_contractor_1.reload).to have_attributes(
        o_id: contractor_1.id,
        is_changed: false
      )

      expect(import_contractor_2.reload).to have_attributes(
        o_id: contractor_2.id,
        is_changed: false
      )
    end
  end
end
