# frozen_string_literal: true

RSpec.describe 'Create new Routeset discriminators', type: :feature do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RoutesetDiscriminatorsFormPage.new }

  let(:attributes) do
    {
      name: 'test discriminator'
    }
  end

  before do
    visit new_routing_routeset_discriminator_path
    attributes.each do |key, value|
      form_page.form.field(key).fill(value)
    end
  end

  it 'creates new discriminator succesfully' do
    form_page.form.submit
    expect(form_page.flashes).to have_flash(:notice, 'Routeset discriminator was successfully created.')

    expect(Routing::RoutesetDiscriminator.last).to have_attributes(
      name: attributes[:name]
    )
  end
end
