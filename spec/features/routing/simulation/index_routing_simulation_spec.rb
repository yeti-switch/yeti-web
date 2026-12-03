# frozen_string_literal: true

RSpec.describe Routing::SimulationForm, 'index' do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::RoutingSimulationIndexPage.new }
  subject { visit routing_simulation_path }

  it 'should load Simulation page' do
    subject
    expect(page).to have_content 'Routing simulation'
    expect(page).to have_current_path '/routing_simulation'
    expect(index_page.flashes).to have_no_flash(:warning)
    expect(index_page.flashes).to have_no_flash(:error)
  end
end
