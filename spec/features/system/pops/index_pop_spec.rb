# frozen_string_literal: true

RSpec.describe 'Index Pops', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::PopsIndexPage.new }

  it 'n+1 checks' do
    pops = create_list(:pop, 2, :filled)
    visit pops_path
    pops.each do |pop|
      expect(index_page.table.row(pop.id)).to have_cell(:id, exact_text: pop.id.to_s)
    end
  end
end
