# frozen_string_literal: true

RSpec.describe 'Show Contractors', type: :feature do
  subject do
    visit contractor_path(record.id)
  end

  include_context :login_as_admin
  let(:show_page) { ActiveAdminPages::ContractorsShowPage.new }
  let!(:record) { create(:vendor) }

  it 'has link to create new contractor' do
    subject
    expect(show_page).to have_action_item('New Contractor')
    within(show_page.action_items.root_element) do
      expect(page).to have_link('New Contractor', href: new_contractor_path, count: 1)
    end
  end
end
