# frozen_string_literal: true

RSpec.describe 'Dialpeer Imports' do
  subject do
    visit dialpeer_imports_path
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::DialpeerImportsIndexPage.new }
  let!(:routing_group) { FactoryBot.create(:routing_group) }
  let!(:contractor) { FactoryBot.create(:vendor) }
  let!(:gateway) { FactoryBot.create(:gateway, contractor: contractor) }
  let!(:dialpeer) { FactoryBot.create(:dialpeer, dialpeer_attrs) }
  let!(:dialpeer_attrs) do
    {
      prefix: '123456',
      src_rewrite_rule: '4587',
      dst_rewrite_rule: '789',
      gateway: gateway,
      routing_group: routing_group,
      src_rewrite_result: '1145',
      dst_rewrite_result: '86554',
      vendor: contractor
    }
  end
  let!(:import) { FactoryBot.create(:importing_dialpeer, :with_names, import_attrs) }
  let!(:import_attrs) do
    attrs = Importing::Dialpeer.import_attributes.map do |attr_name|
      [attr_name.to_sym, dialpeer.public_send(attr_name)]
    end
    {
      o_id: dialpeer.id,
      **attrs.to_h,
      is_changed: false
    }
  end

  it 'renders correct table row' do
    subject
    expect(index_page.table).to have_rows(count: 1)
    row = index_page.table.row(import.id)
    expect(row).to have_cell(:id, exact_text: import.id.to_s)
    expect(row).to have_cell(:o_id, exact_text: dialpeer.id.to_s)
    expect(row).to have_cell(:is_changed, exact_text: 'No')
    expect(row).to have_cell(:prefix, exact_text: import.prefix)
    expect(row).to have_cell(:enabled, exact_text: 'Yes')
    expect(row).to have_cell(:priority, exact_text: import.priority.to_s)
    expect(row).to have_cell(:force_hit_rate, exact_text: 'Empty')
    expect(row).to have_cell(:initial_interval, exact_text: import.initial_interval.to_s)
    expect(row).to have_cell(:initial_rate, exact_text: import.initial_rate.to_s)
    expect(row).to have_cell(:next_interval, exact_text: import.next_interval.to_s)
    expect(row).to have_cell(:next_rate, exact_text: import.next_rate.to_s)
    expect(row).to have_cell(:connect_fee, exact_text: import.connect_fee.to_s)
    expect(row).to have_cell(:reverse_billing, exact_text: 'No')
    expect(row).to have_cell(:lcr_rate_multiplier, exact_text: import.lcr_rate_multiplier.to_s)
    expect(row).to have_cell(:gateway, exact_text: import.gateway.name)
    expect(row).to have_cell(:gateway_group, exact_text: 'Empty')
    expect(row).to have_cell(:routing_group, exact_text: import.routing_group.name)
    expect(row).to have_cell(:routing_tag_ids, exact_text: import.routing_tag_names)
    expect(row).to have_cell(:routing_tag_mode, exact_text: import.routing_tag_mode_name)
    expect(row).to have_cell(:vendor, exact_text: import.vendor.name)
    expect(row).to have_cell(:account, exact_text: import.account.name)
    expect(row).to have_cell(:routeset_discriminator, exact_text: import.routeset_discriminator.name)
    expect(row).to have_cell(:valid_from, exact_text: import.valid_from.strftime('%F %T %Z'))
    expect(row).to have_cell(:valid_till, exact_text: import.valid_till.strftime('%F %T %Z'))
    expect(row).to have_cell(:acd_limit, exact_text: import.acd_limit.to_s)
    expect(row).to have_cell(:asr_limit, exact_text: import.asr_limit.to_s)
    expect(row).to have_cell(:short_calls_limit, exact_text: import.short_calls_limit.to_s)
    expect(row).to have_cell(:capacity, exact_text: 'Empty')
    expect(row).to have_cell(:src_rewrite_rule, exact_text: import.src_rewrite_rule)
    expect(row).to have_cell(:src_rewrite_result, exact_text: import.src_rewrite_result)
    expect(row).to have_cell(:dst_rewrite_rule, exact_text: import.dst_rewrite_rule)
    expect(row).to have_cell(:dst_rewrite_result, exact_text: import.dst_rewrite_result)
  end

  context 'with gateway_group' do
    let!(:gateway_group) { FactoryBot.create(:gateway_group, vendor: contractor) }
    let(:dialpeer_attrs) do
      super().merge gateway: nil,
                    gateway_group: gateway_group
    end

    it 'renders correct table row' do
      subject
      expect(index_page.table).to have_rows(count: 1)
      row = index_page.table.row(import.id)
      expect(row).to have_cell(:id, exact_text: import.id.to_s)
      expect(row).to have_cell(:o_id, exact_text: dialpeer.id.to_s)
      expect(row).to have_cell(:is_changed, exact_text: 'No')
      expect(row).to have_cell(:prefix, exact_text: import.prefix)
      expect(row).to have_cell(:enabled, exact_text: 'Yes')
      expect(row).to have_cell(:priority, exact_text: import.priority.to_s)
      expect(row).to have_cell(:force_hit_rate, exact_text: 'Empty')
      expect(row).to have_cell(:initial_interval, exact_text: import.initial_interval.to_s)
      expect(row).to have_cell(:initial_rate, exact_text: import.initial_rate.to_s)
      expect(row).to have_cell(:next_interval, exact_text: import.next_interval.to_s)
      expect(row).to have_cell(:next_rate, exact_text: import.next_rate.to_s)
      expect(row).to have_cell(:connect_fee, exact_text: import.connect_fee.to_s)
      expect(row).to have_cell(:reverse_billing, exact_text: 'No')
      expect(row).to have_cell(:lcr_rate_multiplier, exact_text: import.lcr_rate_multiplier.to_s)
      expect(row).to have_cell(:gateway, exact_text: 'Empty')
      expect(row).to have_cell(:gateway_group, exact_text: import.gateway_group.name)
      expect(row).to have_cell(:routing_group, exact_text: import.routing_group.name)
      expect(row).to have_cell(:routing_tag_ids, exact_text: import.routing_tag_names)
      expect(row).to have_cell(:routing_tag_mode, exact_text: import.routing_tag_mode_name)
      expect(row).to have_cell(:vendor, exact_text: import.vendor.name)
      expect(row).to have_cell(:account, exact_text: import.account.name)
      expect(row).to have_cell(:routeset_discriminator, exact_text: import.routeset_discriminator.name)
      expect(row).to have_cell(:valid_from, exact_text: import.valid_from.strftime('%F %T %Z'))
      expect(row).to have_cell(:valid_till, exact_text: import.valid_till.strftime('%F %T %Z'))
      expect(row).to have_cell(:acd_limit, exact_text: import.acd_limit.to_s)
      expect(row).to have_cell(:asr_limit, exact_text: import.asr_limit.to_s)
      expect(row).to have_cell(:short_calls_limit, exact_text: import.short_calls_limit.to_s)
      expect(row).to have_cell(:capacity, exact_text: 'Empty')
      expect(row).to have_cell(:src_rewrite_rule, exact_text: import.src_rewrite_rule)
      expect(row).to have_cell(:src_rewrite_result, exact_text: import.src_rewrite_result)
      expect(row).to have_cell(:dst_rewrite_rule, exact_text: import.dst_rewrite_rule)
      expect(row).to have_cell(:dst_rewrite_result, exact_text: import.dst_rewrite_result)
    end
  end

  context 'Apply unique columns', js: true do
    subject do
      visit dialpeer_imports_path
      click_on 'Apply unique columns'
      fill_form!
      click_on 'OK'
    end

    let(:unique_columns) { %w[prefix] }
    let(:fill_form!) { fill_in_tom_select 'Unique Columns', with: unique_columns, search: true }
    let(:import_attrs) { super().merge(o_id: nil, is_changed: nil) }

    shared_examples :should_successfully_apply do
      let(:expected_import_attributes) { { o_id: nil, is_changed: true } }

      it 'should successfully apply' do
        subject
        expect(index_page.flashes).to have_flash(:notice, 'Unique columns applied!')
        expect(import.reload).to have_attributes(expected_import_attributes)
      end
    end

    context 'when form submitted without unique columns and additional filter' do
      let(:fill_form!) { nil }

      include_examples :should_successfully_apply
    end

    context 'when form submitted without unique columns but with additional filter' do
      let(:fill_form!) { fill_in 'Additional SQL filter', with: "tb.id=#{dialpeer.id}" }

      include_examples :should_successfully_apply
    end

    context 'when unique columns match single record' do
      include_examples :should_successfully_apply do
        let(:expected_import_attributes) do
          {
            o_id: dialpeer.id,
            is_changed: false
          }
        end
      end
    end

    context 'when unique columns match multiple records' do
      let!(:second_dialpeer) { FactoryBot.create(:dialpeer, dialpeer_attrs) }

      include_examples :should_successfully_apply do
        let(:expected_import_attributes) do
          {
            o_id: be(dialpeer.id).or(be(second_dialpeer.id)),
            is_changed: false
          }
        end
      end
    end

    context 'when unique columns do not match any record' do
      let(:import_attrs) { super().merge(prefix: '999999') }

      include_examples :should_successfully_apply
    end

    context 'when import has changed attributes' do
      let(:import_attrs) { super().merge(initial_rate: 0.99) }

      include_examples :should_successfully_apply do
        let(:expected_import_attributes) do
          {
            o_id: dialpeer.id,
            is_changed: true
          }
        end
      end
    end
  end
end
