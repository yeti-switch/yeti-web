# frozen_string_literal: true

RSpec.describe 'Create new Load Balancer', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::LoadBalancersFormPage.new }

  before do
    visit new_system_load_balancer_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:signalling_ip).fill('192.168.100.5')
  end

  it 'creates record' do
    subject
    record = System::LoadBalancer.last
    expect(record).to be_present
    expect(record).to have_attributes(
      name: 'test',
      signalling_ip: '192.168.100.5'
    )
  end

  include_examples :changes_records_qty_of, System::LoadBalancer, by: 1
  include_examples :shows_flash_message, :notice, 'Load balancer was successfully created.'
end
