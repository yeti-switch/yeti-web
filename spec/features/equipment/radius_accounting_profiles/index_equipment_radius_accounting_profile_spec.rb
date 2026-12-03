# frozen_string_literal: true

RSpec.describe 'Index Equipment Radius Accounting Profiles', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::RadiusAccountingProfilesIndexPage.new }

  it 'n+1 checks' do
    eq_radius_accounting_profiles = create_list(:accounting_profile, 2, :filled)
    visit equipment_radius_accounting_profiles_path
    eq_radius_accounting_profiles.each do |er_acc_profile|
      expect(index_page.table.row(er_acc_profile.id)).to have_cell(:id, exact_text: er_acc_profile.id.to_s)
    end
  end
end
