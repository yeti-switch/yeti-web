# frozen_string_literal: true

RSpec.describe 'Index Routing Lnp Caches', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    lnp_caches = create_list(:lnp_cache, 2)
    visit lnp_caches_path
    index_page = ActiveAdminPages::LnpCachesIndexPage.new
    lnp_caches.each do |lnp_cache|
      expect(index_page.table.row(lnp_cache.id)).to have_cell(:id, exact_text: lnp_cache.id.to_s)
    end
  end
end
