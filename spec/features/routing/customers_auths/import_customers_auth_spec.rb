# frozen_string_literal: true

RSpec.describe 'Export Customers Auth' do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::CustomersAuthsIndexPage.new }
  let(:import_index_page) { PageObjects::GenericIndexPage.new }

  context 'when there is already exist session of Import' do
    let(:record_attrs) { {} }
    let!(:record) { FactoryBot.create(:importing_customers_auth, record_attrs) }
    let(:privacy_mode_name) { CustomersAuth::PRIVACY_MODES[record.privacy_mode_id] }

    before do
      visit customers_auths_path
      index_page.action_items.click('Import Customers Auths')
    end

    it 'should render index page of "Import session"' do
      expect(import_index_page.flashes).to have_flash(:notice, 'Please finish your previous import session.')
      expect(import_index_page).to have_action_item('Create new ones')
      expect(import_index_page).to have_action_item('Create and update')
      expect(import_index_page).to have_action_item('Only update')
      expect(import_index_page).to have_action_item('Cancel import session')
      expect(import_index_page).to have_action_item('Apply unique columns')

      expect(import_index_page.table).to have_rows(count: 1)
      expect(import_index_page.table).to have_row_with(:privacy_mode_id, privacy_mode_name)
    end

    it 'should cancel current Import session' do
      expect { import_index_page.action_items.click('Cancel import session') }.to change(Importing::CustomersAuth, :count)
      expect(page).to have_current_path customers_auths_path
    end
  end

  context 'when create the new Import session' do
    subject { index_page.action_items.click('Import Customers Auths') }

    before { visit customers_auths_path }

    it 'should render Import form' do
      subject

      expect(page).to have_current_path import_customers_auths_path
      expect(page).to have_field 'Col sep'
      expect(page).to have_field 'Row sep'
      expect(page).to have_field 'Quote char'
      expect(page).to have_no_field 'Script'
      expect(page).to have_field 'File', type: :file
      expect(page).to have_field count: 4
      expect(page).to have_button 'Import'
    end
  end
end
