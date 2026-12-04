# frozen_string_literal: true

RSpec.describe 'Copy Destination', type: :feature do
  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::DestinationsFormPage.new }
  let(:record) { create(:destination, attrs) }

  let(:attrs) do
    {
      prefix: '123'
    }
  end

  before do
    visit destination_path(record.id)
    click_link 'Copy'
  end

  it 'check only not standard attribute **batch_prefix**' do
    within(form_page.form.root_element) do
      expect(page).to have_field('Prefix', with: attrs[:prefix])
    end
  end
end
