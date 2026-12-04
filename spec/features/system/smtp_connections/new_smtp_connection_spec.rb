# frozen_string_literal: true

RSpec.describe 'Create new Smtp Connection', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::SmtpConnectionsFormPage.new }

  before do
    visit new_system_smtp_connection_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:host).fill('test.example.com')
    form_page.form.field(:from_address).fill('rspec@example.com')
  end

  it 'creates record' do
    subject
    record = System::SmtpConnection.last
    expect(record).to be_present
    expect(record).to have_attributes(
      name: 'test',
      host: 'test.example.com',
      from_address: 'rspec@example.com',
      auth_user: '',
      auth_password: '',
      global: true,
      auth_type: 'plain'
    )
  end

  include_examples :changes_records_qty_of, System::SmtpConnection, by: 1
  include_examples :shows_flash_message, :notice, 'Smtp connection was successfully created.'

  context 'with username, password and auth_type cram_md5' do
    before do
      form_page.form.field(:auth_user).fill('qwe')
      form_page.form.field(:auth_password).fill('asd')
      form_page.form.field(:auth_type).fill('cram_md5')
    end

    it 'creates record' do
      subject
      record = System::SmtpConnection.last
      expect(record).to be_present
      expect(record).to have_attributes(
        name: 'test',
        host: 'test.example.com',
        from_address: 'rspec@example.com',
        auth_user: 'qwe',
        auth_password: 'asd',
        global: true,
        auth_type: 'cram_md5'
      )
    end

    include_examples :changes_records_qty_of, System::SmtpConnection, by: 1
    include_examples :shows_flash_message, :notice, 'Smtp connection was successfully created.'
  end
end
