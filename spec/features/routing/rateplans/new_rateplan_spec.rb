# frozen_string_literal: true

RSpec.describe 'Create new Rateplan', type: :feature, js: true do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RateplansFormPage.new }

  let(:attributes) do
    {
      name: 'test rateplan',
      profit_control_mode_id: Routing::RateProfitControlMode::MODES[Routing::RateProfitControlMode::MODE_PER_CALL]
    }
  end

  before do
    visit new_routing_rateplan_path
    attributes.each do |key, value|
      form_page.form.field(key).fill(value)
    end
  end

  it 'creates new rateplan succesfully' do
    form_page.form.submit
    expect(form_page.flashes).to have_flash(:notice, 'Rateplan was successfully created.')

    expect(Routing::Rateplan.last).to have_attributes(
      name: attributes[:name],
      profit_control_mode_id: Routing::RateProfitControlMode::MODE_PER_CALL
    )
  end
end
