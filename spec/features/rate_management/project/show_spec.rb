# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Rate Management Project Show', js: true, bullet: [:n] do
  include_context :login_as_admin

  subject { visit rate_management_project_path(record) }

  let(:show_page) { ActiveAdminPages::ProjectsShowPage.new }

  let(:record) { FactoryBot.create(:rate_management_project, :filled, **record_attrs) }
  let(:record_attrs) do
    {
      capacity: 2,
      enabled: false,
      exclusive_route: false,
      reverse_billing: true,
      force_hit_rate: 0.05
    }
  end

  it 'should correct render show page' do
    subject

    expect(show_page.project_details).to have_row(:id, exact_text: record.id.to_s)
    expect(show_page.project_details).to have_row(:name, exact_text: record.name)
    expect(show_page.project_details).to have_row(:keep_applied_pricelists_days, exact_text: record.keep_applied_pricelists_days.to_s)
    expect(show_page.project_details).to have_row(:created_at, exact_text: record.created_at.strftime('%F %T'))
    expect(show_page.project_details).to have_row(:updated_at, exact_text: record.updated_at.strftime('%F %T'))

    expect(show_page.scope_attributes).to have_row(:routing_group, exact_text: record.routing_group.display_name)
    expect(show_page.scope_attributes).to have_row(:vendor, exact_text: record.vendor.display_name)
    expect(show_page.scope_attributes).to have_row(:account, exact_text: record.account.display_name)
    expect(show_page.scope_attributes).to have_row(:routeset_discriminator, exact_text: record.routeset_discriminator.display_name)

    expect(show_page.constant_attributes).to have_row(:acd_limit, exact_text: record.acd_limit.to_s)
    expect(show_page.constant_attributes).to have_row(:asr_limit, exact_text: record.asr_limit.to_s)
    expect(show_page.constant_attributes).to have_row(:capacity, exact_text: record.capacity.to_s)
    expect(show_page.constant_attributes).to have_row(:dst_number_max_length, exact_text: record.dst_number_max_length.to_s)
    expect(show_page.constant_attributes).to have_row(:dst_number_min_length, exact_text: record.dst_number_min_length.to_s)
    expect(show_page.constant_attributes).to have_row(:dst_rewrite_result, exact_text: record.dst_rewrite_result || 'EMPTY')
    expect(show_page.constant_attributes).to have_row(:dst_rewrite_rule, exact_text: record.dst_rewrite_rule || 'EMPTY')
    expect(show_page.constant_attributes).to have_row(:enabled, exact_text: 'NO')
    expect(show_page.constant_attributes).to have_row(:exclusive_route, exact_text: 'NO')
    expect(show_page.constant_attributes).to have_row(:force_hit_rate, exact_text: record.force_hit_rate.to_s)
    expect(show_page.constant_attributes).to have_row(:initial_interval, exact_text: record.initial_interval.to_s)
    expect(show_page.constant_attributes).to have_row(:lcr_rate_multiplier, exact_text: record.lcr_rate_multiplier.to_s)
    expect(show_page.constant_attributes).to have_row(:next_interval, exact_text: record.next_interval.to_s)
    expect(show_page.constant_attributes).to have_row(:priority, exact_text: record.priority.to_s)
    expect(show_page.constant_attributes).to have_row(:reverse_billing, exact_text: 'YES')
    expect(show_page.constant_attributes).to have_row(:routing_tags, exact_text: 'NOT TAGGED')
    expect(show_page.constant_attributes).to have_row(:short_calls_limit, exact_text: record.short_calls_limit.to_s)
    expect(show_page.constant_attributes).to have_row(:src_name_rewrite_result, exact_text: record.src_name_rewrite_result || 'EMPTY')
    expect(show_page.constant_attributes).to have_row(:src_name_rewrite_rule, exact_text: record.src_name_rewrite_rule || 'EMPTY')
    expect(show_page.constant_attributes).to have_row(:src_rewrite_result, exact_text: record.src_rewrite_result || 'EMPTY')
    expect(show_page.constant_attributes).to have_row(:src_rewrite_rule, exact_text: record.src_rewrite_rule || 'EMPTY')
    expect(show_page.constant_attributes).to have_row(:gateway_group, exact_text: 'EMPTY')
    expect(show_page.constant_attributes).to have_row(:gateway, exact_text: record.gateway.display_name)
    expect(show_page.constant_attributes).to have_row(:routing_tag_mode, exact_text: record.routing_tag_mode_name)
  end

  context 'when project has many routing tags and mode OR' do
    let(:record_attrs) do
      super().merge routing_tag_ids: routing_tags.map(&:id),
                    routing_tag_mode_id: Routing::RoutingTagMode::MODE_OR
    end
    let!(:routing_tags) do
      FactoryBot.create_list(:routing_tag, 20)
    end

    before do
      FactoryBot.create(:routing_tag)
    end

    it 'shows all routing tags', js: false do
      subject

      expect(show_page.constant_attributes.value(:routing_tags).split(' | ')).to match_array record.routing_tags.pluck(:name)
      expect(show_page.constant_attributes).to have_row(:routing_tag_mode, exact_text: 'OR')
    end
  end

  context 'when project has many routing tags and mode AND' do
    let(:record_attrs) do
      super().merge routing_tag_ids: routing_tags.map(&:id),
                    routing_tag_mode_id: Routing::RoutingTagMode::MODE_AND
    end
    let!(:routing_tags) do
      FactoryBot.create_list(:routing_tag, 20)
    end

    before do
      FactoryBot.create(:routing_tag)
    end

    it 'shows all routing tags' do
      subject
      routing_tag_names = record.routing_tags.map { |r| r.name.upcase }
      expect(show_page.constant_attributes).to have_row(:routing_tags, exact_text: routing_tag_names.join(' & '))
      expect(show_page.constant_attributes).to have_row(:routing_tag_mode, exact_text: 'AND')
    end
  end
end
