# frozen_string_literal: true

RSpec.describe 'Create new Api Access', type: :feature, js: true do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::ApiAccessesFormPage.new }

  before do
    @customer = create(:customer)
    @account = create(:account, contractor: @customer)

    visit new_customer_portal_login_path
  end

  context 'with pre-filled form' do
    let(:attributes) do
      {
        login: 'Account',
        password: 'Pass',
        customer_id: @customer.display_name,
        formtastic_allowed_ips: '127.0.0.1,1.1.0.0/16',
        customer_portal_access_profile: 'Default | 1'
      }
    end

    before do
      form_page.form.field(:login).fill(attributes[:login])
      form_page.form.field(:password).fill(attributes[:password])
      form_page.form.field(:customer_id).fill(attributes[:customer_id], search: attributes[:customer_id])
      form_page.form.field(:formtastic_allowed_ips).fill(attributes[:formtastic_allowed_ips])
      form_page.form.field(:customer_portal_access_profile).fill(attributes[:customer_portal_access_profile])
    end

    it 'creates new api access successfully' do
      form_page.form.submit

      expect(form_page.flashes).to have_flash(:notice, 'Api access was successfully created.')

      expect(System::ApiAccess.last).to have_attributes(
                                          login: attributes[:login],
                                          customer_id: @account.contractor.id,
                                          allowed_ips: attributes[:formtastic_allowed_ips].split(',')
                                        )
    end
  end

  context 'validate credentials generator' do
    context 'when credentials is empty' do
      it 'should generate new credential by click on the link in hint for :login with 20 chars' do
        click_link('Click to fill random login')
        login = find_field('system_api_access_login')
        expect(login).to be_present
        expect(login.value).to be_present
        expect(login.value).to match(/\A[a-zA-Z0-9]+\z/)
        expect(login.value.length).to eq(20)
      end

      it 'should generate new credential by click on the link in hint for :password with 20 chars' do
        click_link('Click to fill random password')
        password = find_field('system_api_access_password')
        expect(password).to be_present
        expect(password.value).to be_present
        expect(password.value).to match(/\A[a-zA-Z0-9]+\z/)
        expect(password.value.length).to eq(20)
      end

      it 'should not autogenerate new credential for :login' do
        login = find_field('system_api_access_login')
        expect(login).to be_present
        expect(login.value).to be_empty
      end

      it 'should not autogenerate new credential for :password' do
        password = find_field('system_api_access_password')
        expect(password).to be_present
        expect(password.value).to be_empty
      end
    end

    context 'when credentials are present' do
      before do
        form_page.form.field(:login).fill('TestCredential')
        form_page.form.field(:password).fill('TestCredential')
      end

      it 'should generate new credential by click on the link in hint for :login with 20 chars' do
        click_link('Click to fill random login')
        login = find_field('system_api_access_login')
        expect(login).to be_present
        expect(login.value).to be_present
        expect(login.value).to match(/\A[a-zA-Z0-9]+\z/)
        expect(login.value.length).to eq(20)
        expect(login.value).not_to eq('TestCredential')
      end

      it 'should generate new credential by click on the link in hint for :password with 20 chars' do
        click_link('Click to fill random password')
        password = find_field('system_api_access_password')
        expect(password).to be_present
        expect(password.value).to be_present
        expect(password.value).to match(/\A[a-zA-Z0-9]+\z/)
        expect(password.value.length).to eq(20)
        expect(password.value).not_to eq('TestCredential')
      end

      it 'should not autogenerate new credential for :login' do
        login = find_field('system_api_access_login')
        expect(login).to be_present
        expect(login.value).to be_present
        expect(login.value).to eq('TestCredential')
      end

      it 'should not autogenerate new credential for :password' do
        password = find_field('system_api_access_password')
        expect(password).to be_present
        expect(password.value).to be_present
        expect(password.value).to eq('TestCredential')
      end
    end
  end
end
