# frozen_string_literal: true

RSpec.describe 'Billing Services Show', js: true, bullet: [:n] do
  subject do
    visit service_path(record.id)
  end

  include_context :login_as_admin

  let(:show_page) { ActiveAdminPages::ServicesShowPage.new }
  let!(:account) { create(:account) }
  let!(:service_type) { create(:service_type) }
  let!(:record) { create(:service, :renew_daily, record_attrs) }
  let(:record_attrs) { { name: 'test', account:, type: service_type } }

  it 'displays correct attributes' do
    subject
    expect(show_page.attributes_table).to have_row(:id, exact_text: record.id.to_s)
    expect(show_page.attributes_table).to have_row(:name, exact_text: record.name.to_s)
    expect(show_page.attributes_table).to have_row(:account, exact_text: record.account.display_name)
    expect(show_page.attributes_table).to have_row(:type, exact_text: record.type.name)
    expect(show_page.attributes_table).to have_row(:renew_at, exact_text: record.renew_at.strftime('%F %T'))
    expect(show_page.attributes_table).to have_row(:renew_period, exact_text: record.renew_period.to_s)
    expect(show_page.panel('Variables').body).to have_text JSON.pretty_generate(record.variables)
  end

  context 'without variables' do
    let(:record_attrs) do
      super().merge variables: nil
    end

    it 'displays correct attributes' do
      subject
      expect(show_page.attributes_table).to have_row(:id, exact_text: record.id.to_s)
      expect(show_page.panel('Variables').body).to have_text 'null'
    end
  end

  context 'without renew_period' do
    let(:record_attrs) do
      super().merge renew_period_id: nil, renew_at: nil
    end

    it 'displays correct attributes' do
      subject
      expect(show_page.attributes_table).to have_row(:id, exact_text: record.id.to_s)
      expect(show_page.attributes_table).to have_row(:renew_at, exact_text: 'EMPTY')
      expect(show_page.attributes_table).to have_row(:renew_period, exact_text: 'Disabled')
    end
  end
end
