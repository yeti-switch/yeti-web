# frozen_string_literal: true

RSpec.describe 'Index Routing Plans', type: :feature do
  subject do
    visit routing_routing_plans_path
    fill_in_filters!
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::RoutingPlansIndexPage.new }

  let(:fill_in_filters!) { nil }
  let!(:routing_plans) do
    create_list(:routing_plan, 2, :filled)
  end

  it 'responds with correct records' do
    subject
    expect(index_page.table).to have_rows(count: routing_plans.count)
    routing_plans.each do |routing_plan|
      expect(index_page.table).to have_row_with(:id, routing_plan.id.to_s)
    end
  end

  describe 'account filter', js: true do
    let(:fill_in_filters!) do
      index_page.filters.filter(:customers_auths_account_id_eq).select_option(account_1.display_name, search: account_1.display_name)
      index_page.filters.submit
    end

    let!(:customer_auth_1) { FactoryBot.create(:customers_auth, account: account_1, routing_plan: routing_plan_1) }
    let!(:contractor_1) { FactoryBot.create(:customer) }
    let!(:account_1) { FactoryBot.create(:account, contractor: contractor_1) }
    let!(:routing_plan_1) { FactoryBot.create(:routing_plan) }

    let!(:customer_auth_2) { FactoryBot.create(:customers_auth, :filled, account: account_2, routing_plan: routing_plan_2) }
    let!(:contractor_2) { FactoryBot.create(:vendor) }
    let!(:account_2) { FactoryBot.create(:account, contractor: contractor_2) }
    let!(:routing_plan_2) { FactoryBot.create(:routing_plan) }

    it 'should be filtered by account' do
      subject

      within(index_page.filters.root_element) do
        expect(page).to have_field_tom_select('ASSIGNED TO ACCOUNT', with: account_1.display_name)
      end
      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table).to have_row_with(:id, routing_plan_1.id.to_s)
    end
  end
end
