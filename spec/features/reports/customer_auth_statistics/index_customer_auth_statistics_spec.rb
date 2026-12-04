# frozen_string_literal: true

RSpec.describe 'Customer Auth Statistic', type: :feature, js: true do
  subject do
    visit customer_auth_statistics_path
  end

  include_context :login_as_admin

  let!(:customer_auth_stats) do
    [
      FactoryBot.create(:customer_auth_stats, customer_auth_id: 999),
      FactoryBot.create(:customer_auth_stats),
      FactoryBot.create(:customer_auth_stats)
    ]
  end

  let(:index_page) { ActiveAdminPages::CustomerAuthStatisticsIndexPage.new }

  it 'should render correctly' do
    subject

    expect(index_page.table).to have_rows(count: customer_auth_stats.size)
    customer_auth_stats.each do |cas|
      row = index_page.table.row(cas.id)
      expect(row).to have_cell(:id, exact_text: cas.id.to_s)
      expect(row).to have_cell(:timestamp, exact_text: cas.timestamp.to_fs(:db))
      expect(row).to have_cell(:calls_count, exact_text: cas.calls_count.to_s)
      expect(row).to have_cell(:customer_duration, exact_text: cas.customer_duration.to_s)
      expect(row).to have_cell(:customer_price, exact_text: cas.customer_price.to_s)
      expect(row).to have_cell(:customer_price_no_vat, exact_text: cas.customer_price_no_vat.to_s)
      expect(row).to have_cell(:duration, exact_text: cas.duration.to_s)
      expect(row).to have_cell(:vendor_price, exact_text: cas.vendor_price.to_s)

      customer_auth = cas.customer_auth ? cas.customer_auth.display_name : cas.customer_auth_id.to_s
      expect(row).to have_cell(:customer_auth, exact_text: customer_auth)
    end

    # check correct link to customers_auth page
    customer_auth_stat = customer_auth_stats.last
    expect(index_page.table.row(customer_auth_stat.id)).to have_link(
      customer_auth_stat.customer_auth.display_name,
      href: customers_auth_path(customer_auth_stat.customer_auth)
    )
  end
end
