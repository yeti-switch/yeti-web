# frozen_string_literal: true

RSpec.describe 'Index lnp Databases', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::LnpDatabasesIndexPage.new }

  it 'n+1 checks' do
    lnp_databases = create_list(:lnp_database, 2, :thinq)
    visit lnp_databases_path
    lnp_databases.each do |lnp_database|
      expect(index_page.table.row(lnp_database.id)).to have_cell(:id, exact_text: lnp_database.id.to_s)
    end
  end
end
