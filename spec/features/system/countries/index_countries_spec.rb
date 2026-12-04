# frozen_string_literal: true

RSpec.describe 'Index System Countries', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::CountriesIndexPage.new }

  it 'n+1 checks' do
    countries = create_list(:country, 2, :uniq_name)
    visit system_countries_path
    countries.each do |country|
      expect(index_page.table.row(country.id)).to have_cell(:id, exact_text: country.id.to_s)
    end
  end
end
