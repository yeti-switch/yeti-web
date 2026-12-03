# frozen_string_literal: true

RSpec.describe 'Destination imports', type: :feature do
  include_context :login_as_admin

  let(:index_page) { PageObjects::GenericIndexPage.new }

  subject { visit destination_imports_path }

  context 'with importing destination items' do
    let!(:importing_destination) { create(:importing_destination) }

    it 'should have table with items' do
      subject
      expect(index_page).to have_table
      expect(index_page.table.row(importing_destination.id)).to have_cell(:rate_policy, text: 'Fixed')
    end
  end

  context 'without importing destintaion items' do
    it 'shouldn`t have table with items' do
      subject
      expect(index_page).to have_no_table
      expect(page).to have_text('There are no Destination Imports yet.')
    end
  end
end
