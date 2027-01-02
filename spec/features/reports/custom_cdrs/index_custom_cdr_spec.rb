# frozen_string_literal: true

RSpec.describe 'Index Reports Custom Cdrs', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::CustomCdrsIndexPage.new }

  it 'n+1 checks' do
    custom_cdrs = create_list(:custom_cdr, 2)
    visit custom_cdrs_path
    custom_cdrs.each do |custom_cdr|
      expect(index_page.table.row(custom_cdr.id)).to have_cell(:id, exact_text: custom_cdr.id.to_s)
    end
  end

  it 'shows filters and old SQL filter' do
    customer = create(:customer)
    with_filters = create(:custom_cdr, filters: { customer_id_in: [customer.id], success_eq: false })
    outdated = create(:custom_cdr, filters_old: 'duration > 10')
    visit custom_cdrs_path
    expect(index_page.table.row(with_filters.id)).to have_cell(:filters, text: "Customer in #{customer.display_name}")
    expect(index_page.table.row(with_filters.id)).to have_cell(:filters, text: 'Success equals No')
    expect(index_page.table.row(outdated.id)).to have_cell(:filters, text: 'duration > 10')
  end

  describe 'filter' do
    subject { index_page.filters.submit }

    context 'by all filters', js: false do
      before do
        visit custom_cdrs_path
        index_page.filters.filter(:id_eq).fill_in(with: '123')
        index_page.filters.filter(:group_by_any).select_option('customer_id')
      end

      it 'should reload page without error' do
        subject

        expect(index_page).to have_page_title(text: 'Custom Cdrs')
      end
    end
  end
end
