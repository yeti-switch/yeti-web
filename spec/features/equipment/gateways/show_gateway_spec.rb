# frozen_string_literal: true

RSpec.describe 'Show Gateway', type: :feature, js: true do
  subject do
    visit gateway_path(gateway.id)
  end

  include_context :login_as_admin
  let(:show_page) { ActiveAdminPages::GatewaysShowPage.new }

  let!(:node) { FactoryBot.create(:node) }
  let!(:vendor) { FactoryBot.create(:vendor) }
  let!(:gateway_group) { FactoryBot.create(:gateway_group, vendor: vendor) }
  let!(:gateway) { FactoryBot.create(:gateway, *gateway_traits, **gateway_attrs) }
  let(:gateway_traits) { [:filled] }
  let(:gateway_attrs) { { contractor: vendor, gateway_group: } }

  it 'shows gateway details page' do
    subject
    expect(show_page.attributes_table).to have_row(:id, exact_text: gateway.id.to_s)
  end

  context 'with contact params' do
    let(:gateway_attrs) { super().merge(contact_params: %w[ob lr=on]) }

    it 'shows them joined with ;' do
      subject
      show_page.tabs.switch('Signaling')
      within(show_page.tabs.body('Signaling')) { expect(page).to have_text('ob;lr=on') }
    end
  end

  describe 'incoming registrations tab' do
    context 'when node is active' do
      let(:registration_data) { FactoryBot.attributes_for(:incoming_registration, :filled).stringify_keys }

      before do
        stub_jrpc_request(node.rpc_endpoint, 'registrar.show.aors', [gateway.id]).and_return([registration_data])
        subject
        show_page.tabs.switch('Incoming Registrations')
      end

      it 'shows json payload' do
        # no page object for the JSON viewer
        within(show_page.tabs.body('Incoming Registrations')) { expect(page).to have_css('pre code.json') }
        expect(page).to have_content(registration_data['contact'])
      end
    end

    context 'when node is turned off' do
      before do
        stub_jrpc_connect_error(node.rpc_endpoint)
        subject
        show_page.tabs.switch('Incoming Registrations')
      end

      it 'shows error in json' do
        # no page object for the JSON viewer
        within(show_page.tabs.body('Incoming Registrations')) { expect(page).to have_css('pre code.json') }
        expect(page).to have_content("can't connect to #{node.rpc_endpoint}")
      end
    end
  end

  context 'none external gateway incoming auth fields' do
    let(:gateway_traits) { super() + [:with_incoming_auth] }
    let(:gateway_attrs) { super().merge(external_id: nil) }

    it 'shows gateway details page' do
      subject

      expect(show_page.attributes_table).to have_row(:id, exact_text: gateway.id.to_s)
      show_page.tabs.switch('Signaling')
      expect(show_page.origination_attributes_table).to have_row(:incoming_auth_username, exact_text: gateway.incoming_auth_username)
      expect(show_page.origination_attributes_table).to have_row(:incoming_auth_password, exact_text: gateway.incoming_auth_password)
    end
  end

  context 'external gateway incoming auth fields' do
    let(:gateway_traits) { super() + [:with_incoming_auth] }
    let(:gateway_attrs) { super() }

    it 'shows gateway details page' do
      subject

      expect(show_page.attributes_table).to have_row(:id, exact_text: gateway.id.to_s)
      show_page.tabs.switch('Signaling')
      expect(show_page.origination_attributes_table).to have_no_row(:incoming_auth_username)
      expect(show_page.origination_attributes_table).to have_no_row(:incoming_auth_password)
    end

    context 'when user have policy to allow_incoming_auth_credentials' do
      before do
        policy_roles = Rails.configuration.policy_roles.deep_merge(
          user: { :Gateway => { allow_incoming_auth_credentials: true } }
        )
        allow(Rails.configuration).to receive(:policy_roles).and_return(policy_roles)
      end

      it 'should display credential fields' do
        subject

        expect(show_page.attributes_table).to have_row(:id, exact_text: gateway.id.to_s)
        show_page.tabs.switch('Signaling')
        expect(show_page.origination_attributes_table).to have_row(:incoming_auth_username, exact_text: gateway.incoming_auth_username)
        expect(show_page.origination_attributes_table).to have_row(:incoming_auth_password, exact_text: gateway.incoming_auth_password)
      end
    end
  end
end
