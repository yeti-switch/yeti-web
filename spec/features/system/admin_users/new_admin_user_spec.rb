# frozen_string_literal: true

RSpec.describe 'Create new Admin User', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin do
    let(:admin_user) { FactoryBot.create(:admin_user, roles: ['root']) }
  end
  let(:form_page) { ActiveAdminPages::AdminUsersFormPage.new }

  before do
    visit new_admin_user_path

    form_page.form.field(:email).fill('test@example.com')
    form_page.form.field(:password).fill('thepassword')
    form_page.form.field(:password_confirmation).fill('thepassword')
    form_page.form.field(:roles).fill('user')
  end

  it 'creates record' do
    subject
    record = AdminUser.last
    expect(record).to be_present
    expect(record).to have_attributes(
      email: 'test@example.com',
      encrypted_password: be_present,
      roles: ['user']
    )
  end

  include_examples :changes_records_qty_of, AdminUser, by: 1
  include_examples :shows_flash_message, :notice, 'Admin user was successfully created.'
end
