# frozen_string_literal: true

RSpec.describe 'Index System Cdr Configs', type: :feature do
  include_context :login_as_admin
  let(:show_page) { ActiveAdminPages::CdrConfigsShowPage.new }

  let(:cdr_config) { System::CdrConfig.take || create(:cdr_config) }
  it 'n+1 checks' do
    CdrRoundMode = System::CdrRoundMode.find(cdr_config.call_duration_round_mode_id).name
    visit system_cdr_configs_path
    expect(page).to have_http_status(:ok)
    expect(show_page.attributes_table).to have_row(:call_duration_round_mode, text: CdrRoundMode.to_s)
  end
end
