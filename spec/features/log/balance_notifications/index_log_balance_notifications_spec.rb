# frozen_string_literal: true

RSpec.describe 'Index Log Balance Notifications' do
  subject do
    visit log_balance_notifications_path
  end

  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::BalanceNotificationsIndexPage.new }
  let!(:balance_notifications) do
    create_list(:balance_notification, 5, :with_account)
  end

  before do
    balance_notifications.last.account.destroy!
    balance_notifications.last.reload
  end

  it 'shows correct rows' do
    subject
    expect(index_page.table).to have_rows(count: balance_notifications.size)
    balance_notifications.each do |log_balance_notification|
      expect(index_page.table.row(log_balance_notification.id)).to have_cell(:id, exact_text: log_balance_notification.id.to_s)
    end
  end
end
