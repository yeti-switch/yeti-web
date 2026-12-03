# frozen_string_literal: true

RSpec.describe 'Create new Routing Simulation', type: :feature, js: true do
  subject do
    click_button 'Simulate routing'
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RoutingSimulationFormPage.new }

  let!(:pop) { FactoryBot.create(:pop) }

  before do
    visit routing_simulation_path

    form_page.form.field(:remote_ip).fill('1.1.1.1')
    form_page.form.field(:remote_port).fill('5060')
    form_page.form.field(:src_number).fill('1223321')
    form_page.form.field(:dst_number).fill('122231')
  end

  it 'creates record' do
    subject

    expect(page).to have_selector(:active_admin_panel, 'log')
    expect(page).to have_selector(:active_admin_panel, 'results')
    expect(form_page.results_table).to have_row_with(:src_prefix_in, /#{Regexp.escape('1223321')}/)
    expect(form_page.results_table).to have_row_with(:src_prefix_out, /#{Regexp.escape('1223321')}/)
  end
end
