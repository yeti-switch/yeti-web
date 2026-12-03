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

  describe 'filter' do
    subject { index_page.filters.submit }

    context 'by all filters', js: false do
      before do
        visit custom_cdrs_path
        index_page.filters.filter(:id_eq).fill_in(with: '123')
        index_page.filters.filter(:group_by_any).select_option('customer_id')
        index_page.filters.filter(:filter_eq).fill_in(with: 'filter')
      end

      it 'should reload page without error' do
        subject

        expect(index_page).to have_page_title(text: 'Custom Cdrs')
      end
    end
  end
end
