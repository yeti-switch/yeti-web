# frozen_string_literal: true

RSpec.describe 'Create Import Contractors', type: :feature, js: true do
  subject do
    form_page.form.submit
    expect(page).to have_current_path(importing_contractors_path)
  end

  include_context :login_as_admin
  let(:contractors_index_page) { ActiveAdminPages::ContractorsIndexPage.new }
  let(:form_page) { ActiveAdminPages::ContractorImportsFormPage.new }
  let(:index_page) { ActiveAdminPages::ContractorImportsIndexPage.new }
  let!(:smtp_connection) { create(:smtp_connection, name: 'test_smtp_conn') }
  before { create_list(:vendor, 2, smtp_connection: smtp_connection) }

  before do
    visit contractors_path
    contractors_index_page.action_items.click('Import Contractors')
    expect(page).to have_current_path(import_contractors_path)
    attach_file 'File', Rails.root.join('spec/fixtures/files/import_contractors.csv')
  end

  it 'creates import' do
    subject

    expect(index_page.table).to have_rows(count: 2)
    expect(index_page.table.rows.count { |row| row.has_cell?(:o_id, exact_text: '', wait: false) }).to eq(2)
    expect(index_page.table.rows.count { |row| row.has_cell?(:is_changed, exact_text: '', wait: false) }).to eq(2)
  end

  it 'creates correct import records', :aggregate_failures do
    expect { subject }.to change { Importing::Contractor.count }.by(2)

    import_accounts = Importing::Contractor.last(2)

    # see spec/fixtures/files/import_contractors.csv
    expect(import_accounts.first).to have_attributes(
      o_id: nil,
      is_changed: nil,
      name: 'contractor2',
      enabled: true,
      vendor: true,
      customer: false,
      smtp_connection_name: smtp_connection.name,
      smtp_connection_id: smtp_connection.id
    )

    expect(import_accounts.second).to have_attributes(
      o_id: nil,
      is_changed: nil,
      name: 'contractor1',
      enabled: true,
      vendor: false,
      customer: true,
      smtp_connection_name: '',
      smtp_connection_id: nil
    )
  end
end
