# frozen_string_literal: true

RSpec.describe 'Create new RateGroup Duplicator', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RateGroupDuplicatorsFormPage.new }

  let!(:rate_group) { FactoryBot.create(:rate_group) }
  before do
    visit new_routing_rate_group_duplicator_path(from: rate_group.id)
    form_page.form.field(:name).fill("#{rate_group.name} dup")
  end

  it 'creates record' do
    expect {
      subject
      expect(form_page.flashes).to have_flash(:notice, 'Rate group duplicator was successfully created.')
    }.to change { Routing::RateGroup.count }.by(1)
    record = Routing::RateGroup.last!
    expect(record).to have_attributes(
      name: "#{rate_group.name} dup"
    )
  end
end
