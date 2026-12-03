# frozen_string_literal: true

RSpec.describe 'Create new Pop', type: :feature do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::PopsFormPage.new }

  let(:attributes) do
    {
      id: 1,
      name: 'test POP'
    }
  end

  before do
    visit new_pop_path

    attributes.each do |key, value|
      form_page.form.field(key).fill(value)
    end
  end

  it 'creates new POP succesfully' do
    form_page.form.submit

    expect(form_page.flashes).to have_flash(:notice, 'Pop was successfully created.')

    expect(Pop.last).to have_attributes(
      id: attributes[:id],
      name: attributes[:name]
    )
  end
end
