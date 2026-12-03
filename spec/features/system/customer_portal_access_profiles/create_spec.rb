# frozen_string_literal: true

RSpec.describe 'Customer Portal Access Profile' do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::CustomerPortalAccessProfilesFormPage.new }

  describe 'create' do
    subject { click_on('Create Customer portal access profile') }

    context 'when name is blank' do
      before { visit new_customer_portal_access_profile_path }

      it 'should return validation error' do
        subject

        expect(form_page.form).to have_field_error(:name, "can't be blank")
      end
    end
  end
end
