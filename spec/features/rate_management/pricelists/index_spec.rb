# frozen_string_literal: true

RSpec.describe 'Rate Management Pricelists', bullet: [:n], js: true do
  include_context :login_as_admin

  subject { visit rate_management_pricelists_path(scope: :all) }

  let(:index_page) { ActiveAdminPages::PricelistsIndexPage.new }

  let!(:pricelists) do
    [
      FactoryBot.create(:rate_management_pricelist, :with_project, items_qty: 1, valid_from: 2.days.from_now),
      FactoryBot.create(:rate_management_pricelist, :with_project, :applied, items_qty: 2, valid_from: nil),
      FactoryBot.create(:rate_management_pricelist, :with_project, items_qty: 5, retain_enabled: true),
      FactoryBot.create(:rate_management_pricelist, :with_project, items_qty: 10, retain_priority: true),
      FactoryBot.create(:rate_management_pricelist, :with_project, items_qty: 17, retain_enabled: true, retain_priority: true)
    ]
  end

  it 'should render correct table' do
    subject
    expect(index_page.table).to have_rows(count: pricelists.size)
    pricelists.each do |pricelist|
      row = index_page.table.row(pricelist.id)
      expect(row).to have_cell(:id, exact_text: pricelist.id.to_s)
      expect(row).to have_cell(:name, exact_text: pricelist.name)
      expect(row).to have_cell(:project, exact_text: pricelist.project.display_name)
      expect(row).to have_cell(:state, exact_text: pricelist.state_name.upcase)
      expect(row).to have_cell(:filename, exact_text: pricelist.filename)
      expect(row).to have_cell(:retain_enabled, exact_text: pricelist.retain_enabled ? 'YES' : 'NO')
      expect(row).to have_cell(:retain_priority, exact_text: pricelist.retain_priority ? 'YES' : 'NO')
      expect(row).to have_cell(:filename, exact_text: pricelist.filename)
      expect(row).to have_cell(:valid_from, exact_text: pricelist.valid_from&.strftime('%F %T') || 'NOW')
      expect(row).to have_cell(:valid_till, exact_text: pricelist.valid_till.strftime('%F %T'))
      expect(row).to have_cell(:applied_at, exact_text: pricelist.applied_at&.strftime('%F %T') || '')
      expect(row).to have_link("items (#{pricelist.items.count})", href: rate_management_pricelist_pricelist_items_path(pricelist))
    end

    expect(index_page.batch_actions).to have_action('Delete Selected')
  end
end
