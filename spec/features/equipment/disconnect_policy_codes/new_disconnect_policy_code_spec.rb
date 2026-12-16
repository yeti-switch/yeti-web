# frozen_string_literal: true

RSpec.describe 'Create new Disconnect Policy Code', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::DisconnectPolicyCodesFormPage.new }
  let!(:disconnect_policy) { FactoryBot.create(:disconnect_policy) }
  let!(:disconnect_code) { DisconnectCode.find_by!(reason: 'Unauthorized') }

  before do
    visit new_disconnect_policy_code_path

    form_page.form.field(:policy).fill(disconnect_policy.display_name)
    form_page.form.field(:code).fill(disconnect_code.display_name)
  end

  it 'creates record' do
    subject
    record = DisconnectPolicyCode.last
    expect(record).to be_present
    expect(record).to have_attributes(
      code_id: disconnect_code.id,
      policy_id: disconnect_policy.id,
      stop_hunting: true,
      pass_reason_to_originator: false,
      rewrited_code: nil,
      rewrited_reason: '',
      q850_cause: nil,
      q850_text: ''
    )
  end

  include_examples :changes_records_qty_of, DisconnectPolicyCode, by: 1
  include_examples :shows_flash_message, :notice, 'Disconnect policy code was successfully created.'

  context 'with Q.850 cause' do
    before do
      form_page.form.field(:q850_cause).fill(System::Q850::CAUSES[System::Q850::CAUSE17])
      form_page.form.field(:q850_text).fill('Busy here')
    end

    it 'creates record' do
      subject
      record = DisconnectPolicyCode.last
      expect(record).to be_present
      expect(record).to have_attributes(
        code_id: disconnect_code.id,
        policy_id: disconnect_policy.id,
        q850_cause: System::Q850::CAUSE17,
        q850_text: 'Busy here'
      )
    end
  end
end
