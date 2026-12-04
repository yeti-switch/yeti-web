# frozen_string_literal: true

RSpec.describe 'Index Radius Auth Profiles', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::RadiusAuthProfilesIndexPage.new }
  let!(:customers_auth) { create(:customers_auth) }
  it 'n+1 checks' do
    equipment_radius_auth_profiles = create_list(:auth_profile, 2, :filled)
    visit equipment_radius_auth_profiles_path
    equipment_radius_auth_profiles.each do |equipment_radius_auth_profile|
      expect(index_page.table.row(equipment_radius_auth_profile.id)).to have_cell(:id, exact_text: equipment_radius_auth_profile.id.to_s)
    end
  end
end
