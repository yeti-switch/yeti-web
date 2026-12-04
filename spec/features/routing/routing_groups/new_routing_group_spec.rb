# frozen_string_literal: true

RSpec.describe 'Create new Routing Group', type: :feature do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RoutingGroupsFormPage.new }

  let(:attributes) do
    {
      name: 'test routing group'
    }
  end

  before do
    visit new_routing_routing_group_path
    attributes.each do |key, value|
      form_page.form.field(key).fill(value)
    end
  end

  it 'creates new routing group succesfully' do
    form_page.form.submit
    expect(form_page.flashes).to have_flash(:notice, 'Routing group was successfully created.')

    expect(Routing::RoutingGroup.last).to have_attributes(
      name: attributes[:name]
    )
  end
end
