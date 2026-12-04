# frozen_string_literal: true

RSpec.describe 'Billing Services Destroy' do
  include_context :login_as_admin

  let(:show_page) { ActiveAdminPages::ServicesShowPage.new }
  let(:index_page) { ActiveAdminPages::ServicesIndexPage.new }
  let!(:account) { create(:account) }
  let(:service_type_attrs) { {} }
  let!(:service_type) { create(:service_type, service_type_attrs) }
  let!(:record) { create(:service, :renew_daily, record_attrs) }
  let(:record_attrs) { { name: 'test', account:, type: service_type } }

  describe 'from show page', :js do
    subject { show_page.action_items.click('Delete Services') }

    before { visit service_path(record) }

    it 'should be destroyed' do
      subject

      expect(index_page.flashes).to have_flash(:notice, exact_text: 'Service was successfully destroyed.')
    end
  end
end
