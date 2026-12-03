# frozen_string_literal: true

RSpec.describe 'Billing Service Types Index', js: true, bullet: [:n] do
  subject do
    visit service_types_path
  end

  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::ServiceTypesIndexPage.new }
  let!(:records) do
    [
      create(:service_type),
      create(:service_type, force_renew: true),
      create(:service_type, variables: nil)
    ]
  end

  it 'displays correct table' do
    subject
    expect(index_page.table).to have_rows(count: records.count)
    records.each do |record|
      expect(index_page.table).to have_row_with(:id, record.id.to_s)
    end
  end
end
