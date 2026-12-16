# frozen_string_literal: true

RSpec.describe 'Update System Disconnect Code', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::DisconnectCodesFormPage.new }

  before do
    visit edit_disconnect_code_path(disconnect_code.id)
  end

  context 'with TM code' do
    let(:disconnect_code) { DisconnectCode.find(DisconnectCode::DC_NO_ROUTES) }

    before do
      form_page.form.field(:q850_cause).fill(System::Q850::CAUSES[System::Q850::CAUSE34_NOCIRCUIT])
      form_page.form.field(:q850_text).fill('No routes')
    end

    it 'updates Q.850 cause' do
      expect { subject }.to change { disconnect_code.reload.q850_cause }.from(3).to(System::Q850::CAUSE34_NOCIRCUIT)
      expect(disconnect_code.q850_text).to eq('No routes')
    end

    include_examples :shows_flash_message, :notice, 'Disconnect code was successfully updated.'
  end

  context 'with SIP code' do
    let(:disconnect_code) { DisconnectCode.find_by!(namespace_id: DisconnectCode::NS_SIP, code: 486) }

    before do
      form_page.form.field(:q850_cause).fill(System::Q850::CAUSES[System::Q850::CAUSE17])
    end

    it 'updates Q.850 cause' do
      expect { subject }.to change { disconnect_code.reload.q850_cause }.from(nil).to(System::Q850::CAUSE17)
    end

    include_examples :shows_flash_message, :notice, 'Disconnect code was successfully updated.'
  end
end
