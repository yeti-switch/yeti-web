# frozen_string_literal: true

RSpec.describe 'Index System Lnp Resolvers', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::LnpResolversIndexPage.new }

  it 'n+1 checks' do
    system_lnp_resolvers = create_list(:lnp_resolver, 2)
    visit system_lnp_resolvers_path
    system_lnp_resolvers.each do |system_lnp_resolver|
      expect(index_page.table.row(system_lnp_resolver.id)).to have_cell(:id, exact_text: system_lnp_resolver.id.to_s)
    end
  end
end
