# frozen_string_literal: true

RSpec.describe 'Index System Event Subscriptions', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::EventSubscriptionsIndexPage.new }

  it 'n+1 checks' do
    notification_alerts = create_list(:event_subscription, 2)
    visit event_subscriptions_path
    notification_alerts.each do |n_alert|
      expect(index_page.table.row(n_alert.id)).to have_cell(:id, exact_text: n_alert.id.to_s)
    end
  end
end
