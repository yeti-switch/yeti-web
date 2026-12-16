# frozen_string_literal: true

RSpec.describe 'Update Global configuration', type: :feature, js: true do
  subject do
    click_button 'Update Gui config'
  end

  include_context :login_as_admin
  let(:gui_config) { GuiConfig.instance }

  before do
    visit edit_gui_config_path(gui_config.id)
    fill_in_tom_select 'Q.850 Reason', with: System::Q850::MODES[System::Q850::MODE_RELAY]
  end

  it 'updates Q.850 Reason mode' do
    expect { subject }.to change { gui_config.reload.q850_mode_id }
      .from(System::Q850::MODE_DISABLED).to(System::Q850::MODE_RELAY)
  end

  include_examples :increments_system_state, 'translations'
  include_examples :shows_flash_message, :notice, 'Gui config was successfully updated.'
end
