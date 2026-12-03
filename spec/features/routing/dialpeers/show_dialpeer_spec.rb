# frozen_string_literal: true

RSpec.describe 'Show Dialpeer', type: :feature, js: true do
  include_context :login_as_admin

  subject do
    visit dialpeer_path(dialpeer.id)
    fill_filters!
  end

  let(:show_page) { ActiveAdminPages::DialpeersShowPage.new }
  let(:fill_filters!) { nil }
  let!(:vendor) { FactoryBot.create(:vendor) }
  let!(:gateway) { FactoryBot.create(:gateway, contractor: vendor) }
  let!(:routing_tags) do
    FactoryBot.create_list(:routing_tag, 5)
  end
  let!(:dialpeer) { create(:dialpeer, dialpeer_attrs) }
  let(:dialpeer_attrs) do
    {
      prefix: '99912',
      vendor: vendor,
      gateway: gateway,
      capacity: 100,
      routing_tag_ids: [routing_tags.first.id, routing_tags.third.id, nil]
    }
  end

  it 'shows correct details page' do
    subject
    expect(show_page.attributes_table).to have_row(:prefix, exact_text: dialpeer.prefix)
    expect(show_page.attributes_table).to have_row(:dst_number_min_length, exact_text: dialpeer.dst_number_min_length.to_s)
    expect(show_page.attributes_table).to have_row(:dst_number_max_length, exact_text: dialpeer.dst_number_max_length.to_s)
    expect(show_page.attributes_table).to have_row(:country, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:network, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:enabled, exact_text: 'YES')
    expect(show_page.attributes_table).to have_row(:locked, exact_text: 'NO')
    expect(show_page.attributes_table).to have_row(:routing_group, exact_text: dialpeer.routing_group.display_name)
    expect(show_page.attributes_table.value(:routing_tags).split(' | ')).to match_array [routing_tags.first.name.upcase, routing_tags.third.name.upcase, 'ANY TAG']
    expect(show_page.attributes_table).to have_row(:routing_tag_mode, exact_text: 'OR')
    expect(show_page.attributes_table).to have_row(:vendor, exact_text: dialpeer.vendor.display_name)
    expect(show_page.attributes_table).to have_row(:account, exact_text: dialpeer.account.display_name)
    expect(show_page.attributes_table).to have_row(:routeset_discriminator, exact_text: dialpeer.routeset_discriminator.display_name)
    expect(show_page.attributes_table).to have_row(:priority, exact_text: dialpeer.priority.to_s)
    expect(show_page.attributes_table).to have_row(:force_hit_rate, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:exclusive_route, exact_text: 'NO')
    expect(show_page.attributes_table).to have_row(:initial_interval, exact_text: dialpeer.initial_interval.to_s)
    expect(show_page.attributes_table).to have_row(:initial_rate, exact_text: dialpeer.initial_rate.to_s)
    expect(show_page.attributes_table).to have_row(:next_interval, exact_text: dialpeer.next_interval.to_s)
    expect(show_page.attributes_table).to have_row(:next_rate, exact_text: dialpeer.next_rate.to_s)
    expect(show_page.attributes_table).to have_row(:lcr_rate_multiplier, exact_text: dialpeer.lcr_rate_multiplier.to_s)
    expect(show_page.attributes_table).to have_row(:connect_fee, exact_text: dialpeer.connect_fee.to_s)
    expect(show_page.attributes_table).to have_row(:reverse_billing, exact_text: 'NO')
    expect(show_page.attributes_table).to have_row(:gateway, exact_text: dialpeer.gateway.display_name)
    expect(show_page.attributes_table).to have_row(:gateway_group, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:valid_from, exact_text: dialpeer.valid_from.strftime('%F %T'))
    expect(show_page.attributes_table).to have_row(:valid_till, exact_text: dialpeer.valid_till.strftime('%F %T'))
    expect(show_page.attributes_table).to have_row(:capacity, exact_text: dialpeer.capacity.to_s)
    expect(show_page.attributes_table).to have_row(:src_name_rewrite_rule, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:src_name_rewrite_result, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:src_rewrite_rule, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:src_rewrite_result, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:dst_rewrite_rule, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:dst_rewrite_result, exact_text: 'EMPTY')
    expect(show_page.attributes_table).to have_row(:acd_limit, exact_text: dialpeer.acd_limit.to_s)
    expect(show_page.attributes_table).to have_row(:asr_limit, exact_text: dialpeer.asr_limit.to_s)
    expect(show_page.attributes_table).to have_row(:short_calls_limit, exact_text: dialpeer.short_calls_limit.to_s)
    expect(show_page.attributes_table).to have_row(:created_at, exact_text: dialpeer.created_at.strftime('%F %T'))
    expect(show_page.attributes_table).to have_row(:external_id, exact_text: dialpeer.external_id.to_s)
    expect(show_page.attributes_table).to have_row(:current_rate_id, exact_text: 'EMPTY')
  end

  context 'when dialpeer not tagged' do
    let(:dialpeer_attrs) do
      super().merge routing_tag_ids: []
    end

    it 'shows correct details page' do
      subject
      expect(show_page.attributes_table).to have_row(:prefix, exact_text: dialpeer.prefix)
      expect(show_page.attributes_table).to have_row(:routing_tags, exact_text: 'NOT TAGGED')
    end
  end
end
