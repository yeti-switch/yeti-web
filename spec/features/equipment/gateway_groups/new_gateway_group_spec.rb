# frozen_string_literal: true

RSpec.describe 'Create new Gateway group', type: :feature, js: true do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::GatewayGroupsFormPage.new }

  let(:attributes) do
    {
      name: 'GW group',
      balancing_mode_id: 'Priority/Weight balancing'
    }
  end

  before do
    @vendor = create(:vendor)
    visit new_gateway_group_path

    form_page.form.field(:name).fill(attributes[:name])
    form_page.form.field(:vendor_id).fill(@vendor.display_name, search: @vendor.name)
    form_page.form.field(:balancing_mode_id).fill(attributes[:balancing_mode_id])
  end

  it 'creates new gateway group succesfully' do
    form_page.form.submit

    expect(form_page.flashes).to have_flash(:notice, 'Gateway group was successfully created.')

    expect(GatewayGroup.last).to have_attributes(
      name: attributes[:name],
      vendor_id: @vendor.id,
      balancing_mode_id: 1
    )
  end
end
