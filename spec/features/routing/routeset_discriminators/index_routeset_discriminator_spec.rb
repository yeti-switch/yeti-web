# frozen_string_literal: true

RSpec.describe 'Index Routeset Discriminators', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    routeset_discriminators = create_list(:routeset_discriminator, 2)
    visit routing_routeset_discriminators_path
    index_page = ActiveAdminPages::RoutesetDiscriminatorsIndexPage.new
    routeset_discriminators.each do |routeset_discriminator|
      expect(index_page.table.row(routeset_discriminator.id)).to have_cell(:id, exact_text: routeset_discriminator.id.to_s)
    end
  end
end
