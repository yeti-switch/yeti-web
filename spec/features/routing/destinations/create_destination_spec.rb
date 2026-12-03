# frozen_string_literal: true

RSpec.describe 'Create new Destinations', type: :feature do
  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::DestinationsFormPage.new }

  context 'success' do
    let!(:tag) { create(:routing_tag, :ua) }
    let!(:rate_group) { create(:rate_group) }
    let!(:rateplan) { create(:rateplan) }
    let!(:currency) { create(:currency) }

    let(:attributes) do
      {
        batch_prefix: '123',
        enabled: true,
        reject_calls: true,
        rate_group_id: rate_group.name,
        currency_id: currency.name,
        reverse_billing: true,
        initial_rate: 60,
        next_rate: 30,
        profit_control_mode_id: rateplan.profit_control_mode_name,
        routing_tag_ids: [tag.name, Routing::RoutingTag::ANY_TAG]
      }
    end

    before do
      visit new_destination_path

      form = form_page.form
      form.field(:batch_prefix).fill(attributes[:batch_prefix])
      form.field(:enabled).fill(attributes[:enabled])
      form.field(:reject_calls).fill(attributes[:reject_calls])
      form.field(:rate_group).fill(attributes[:rate_group_id])
      form.field(:currency).fill(attributes[:currency_id])
      form.field(:reverse_billing).fill(attributes[:reverse_billing])
      form.field(:initial_rate).fill(attributes[:initial_rate])
      form.field(:next_rate).fill(attributes[:next_rate])
      form.field(:profit_control_mode_id).fill(attributes[:profit_control_mode_id])
      attributes[:routing_tag_ids].each { |name| form.field(:routing_tag_ids).fill(name) }
    end

    it 'creates new Destination and show it' do
      form_page.form.submit
      expect(page).to have_current_path(%r{\A/destinations/\d+\z})

      expect(Routing::Destination.last).to have_attributes(
        prefix: attributes[:batch_prefix],
        enabled: attributes[:enabled],
        reject_calls: attributes[:reject_calls],
        rate_group_id: rate_group.id,
        reverse_billing: true,
        initial_rate: attributes[:initial_rate],
        next_rate: attributes[:next_rate],
        profit_control_mode_id: rateplan.profit_control_mode_id,
        routing_tag_ids: [tag.id, nil]
      )
    end
  end
end
