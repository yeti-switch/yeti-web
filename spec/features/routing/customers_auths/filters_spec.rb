# frozen_string_literal: true

RSpec.describe 'Filter Customers Auths records', :js do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::CustomersAuthsIndexPage.new }
  let!(:_customers_auths_list) { create_list :customers_auth, 2 }
  before { visit customers_auths_path }

  context 'by' do
    context '"SRC PREFIX"' do
      prefix = '_src_'
      let!(:customers_auth_src) { create(:customers_auth, src_prefix: [prefix]) }
      it 'should have filtered record only' do
        index_page.filters.filter(:src_prefix_array_contains).fill_in(with: prefix)
        index_page.filters.submit
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row(customers_auth_src.id)
        expect(index_page.table.row(customers_auth_src.id)).to have_cell(:id, exact_text: customers_auth_src.id.to_s)
        expect(index_page.filters.filter(:src_prefix_array_contains)).to have_value(prefix)
      end
    end

    context '"DST PREFIX"' do
      prefix = '_dst_'
      let!(:customers_auth_dst) { create(:customers_auth, dst_prefix: [prefix]) }
      it 'should have filtered record only' do
        index_page.filters.filter(:dst_prefix_array_contains).fill_in(with: prefix)
        index_page.filters.submit
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row(customers_auth_dst.id)
        expect(index_page.table.row(customers_auth_dst.id)).to have_cell(:id, exact_text: customers_auth_dst.id.to_s)
        expect(index_page.filters.filter(:dst_prefix_array_contains)).to have_value(prefix)
      end
    end

    context '"URI DOMAIN"' do
      domain = 'main.com'
      let!(:customers_auth_domain) { create(:customers_auth, uri_domain: [domain]) }
      it 'should have filtered record only' do
        index_page.filters.filter(:uri_domain_array_contains).fill_in(with: domain)
        index_page.filters.submit
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row(customers_auth_domain.id)
        expect(index_page.table.row(customers_auth_domain.id)).to have_cell(:id, exact_text: customers_auth_domain.id.to_s)
        expect(index_page.filters.filter(:uri_domain_array_contains)).to have_value(domain)
      end
    end

    context '"FROM DOMAIN"' do
      domain = 'main.com'
      let!(:customers_auth_f_domain) { create(:customers_auth, from_domain: [domain]) }
      it 'should have filtered record only' do
        index_page.filters.filter(:from_domain_array_contains).fill_in(with: domain)
        index_page.filters.submit
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row(customers_auth_f_domain.id)
        expect(index_page.table.row(customers_auth_f_domain.id)).to have_cell(:id, exact_text: customers_auth_f_domain.id.to_s)
        expect(index_page.filters.filter(:from_domain_array_contains)).to have_value(domain)
      end
    end

    context '"TO DOMAIN"' do
      domain = 'main.com'
      let!(:customers_auth_t_domain) { create(:customers_auth, to_domain: [domain]) }
      it 'should have filtered record only' do
        index_page.filters.filter(:to_domain_array_contains).fill_in(with: domain)
        index_page.filters.submit
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row(customers_auth_t_domain.id)
        expect(index_page.table.row(customers_auth_t_domain.id)).to have_cell(:id, exact_text: customers_auth_t_domain.id.to_s)
        expect(index_page.filters.filter(:to_domain_array_contains)).to have_value(domain)
      end
    end

    context '"X-YETI-AUTH"' do
      domain = 'string'
      let!(:customers_auth_x_domain) { create(:customers_auth, x_yeti_auth: [domain]) }
      it 'should have filtered record only' do
        index_page.filters.filter(:x_yeti_auth_array_contains).fill_in(with: domain)
        index_page.filters.submit
        expect(index_page.table).to have_rows(count: 1)
        expect(index_page.table).to have_row(customers_auth_x_domain.id)
        expect(index_page.table.row(customers_auth_x_domain.id)).to have_cell(:id, exact_text: customers_auth_x_domain.id.to_s)
        expect(index_page.filters.filter(:x_yeti_auth_array_contains)).to have_value(domain)
      end
    end
  end

  # The default ActiveAdmin string filter declares :cont/:eq/:start/:end
  # predicates (e.g. the "Name" filter); numeric filters declare :eq/:gt/:lt.
  # Both predicate families are relabelled via config/locales/ransack.en.yml.
  context 'predicate operator labels' do
    def option_texts(filter)
      filter.root_element.all('option', visible: :all).map { |o| o.text.strip }
    end

    it 'labels the default string filter predicates from the locale' do
      expect(option_texts(index_page.filters.filter(:name)))
        .to match_array(ransack_predicate_labels(:eq, :cont, :start, :end))
    end

    it 'labels numeric filter predicates from the locale' do
      expect(option_texts(index_page.filters.filter(:id)))
        .to match_array(ransack_predicate_labels(:eq, :gt, :lt))
    end
  end
end
