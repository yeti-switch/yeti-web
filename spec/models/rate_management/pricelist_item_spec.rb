# frozen_string_literal: true

# == Schema Information
#
# Table name: ratemanagement.pricelist_items
# Database name: primary
#
#  id                        :bigint(8)        not null, primary key
#  acd_limit                 :float(24)
#  asr_limit                 :float(24)
#  attempt_fee               :decimal(, )      default(0.0), not null
#  capacity                  :integer(2)
#  connect_fee               :decimal(, )      not null
#  detected_dialpeer_ids     :bigint(8)        default([]), is an Array
#  dst_number_max_length     :integer(2)       not null
#  dst_number_min_length     :integer(2)       not null
#  dst_rewrite_result        :string
#  dst_rewrite_rule          :string
#  enabled                   :boolean
#  exclusive_route           :boolean          not null
#  force_hit_rate            :float
#  initial_interval          :integer(2)       not null
#  initial_rate              :decimal(, )      not null
#  lcr_rate_multiplier       :decimal(, )
#  next_interval             :integer(2)       not null
#  next_rate                 :decimal(, )      not null
#  prefix                    :string           default(""), not null
#  priority                  :integer(4)
#  reverse_billing           :boolean          default(FALSE)
#  routing_tag_ids           :integer(2)       default([]), not null, is an Array
#  short_calls_limit         :float(24)        not null
#  src_name_rewrite_result   :string
#  src_name_rewrite_rule     :string
#  src_rewrite_result        :string
#  src_rewrite_rule          :string
#  to_delete                 :boolean          default(FALSE), not null
#  valid_from                :datetime
#  valid_till                :datetime         not null
#  account_id                :integer(4)
#  currency_id               :integer(2)       default(0), not null
#  dialpeer_id               :bigint(8)
#  gateway_group_id          :integer(4)
#  gateway_id                :integer(4)
#  pricelist_id              :integer(4)       not null
#  routeset_discriminator_id :integer(2)
#  routing_group_id          :integer(4)
#  routing_tag_mode_id       :integer(2)       default(0)
#  vendor_id                 :integer(4)
#
# Indexes
#
#  index_ratemanagement.pricelist_items_on_account_id               (account_id)
#  index_ratemanagement.pricelist_items_on_dialpeer_id              (dialpeer_id)
#  index_ratemanagement.pricelist_items_on_gateway_group_id         (gateway_group_id)
#  index_ratemanagement.pricelist_items_on_gateway_id               (gateway_id)
#  index_ratemanagement.pricelist_items_on_pricelist_id             (pricelist_id)
#  index_ratemanagement.pricelist_items_on_routing_group_id         (routing_group_id)
#  index_ratemanagement.pricelist_items_on_routing_tag_mode_id      (routing_tag_mode_id)
#  index_ratemanagement.pricelist_items_on_vendor_id                (vendor_id)
#  index_ratemanagement.pricelistitems_on_routesetdiscriminator_id  (routeset_discriminator_id)
#
# Foreign Keys
#
#  fk_rails_2bccc045c8               (pricelist_id => ratemanagement.pricelists.id)
#  fk_rails_2f466a9c79               (routeset_discriminator_id => routeset_discriminators.id)
#  fk_rails_5952853742               (routing_group_id => routing_groups.id)
#  fk_rails_935caa9063               (gateway_group_id => gateway_groups.id)
#  fk_rails_995ef47750               (vendor_id => contractors.id)
#  fk_rails_e6d13b64c3               (dialpeer_id => dialpeers.id)
#  fk_rails_f7be9605b8               (account_id => accounts.id)
#  fk_rails_fc08843331               (gateway_id => gateways.id)
#  pricelist_items_currency_id_fkey  (currency_id => currencies.id)
#
RSpec.describe RateManagement::PricelistItem do
  describe '.to_change_rate_fields' do
    subject { described_class.to_change_rate_fields }

    let(:currency) { FactoryBot.create(:currency, rate: 1.25) }
    let(:dialpeer) do
      FactoryBot.create(:dialpeer, initial_rate: 0.1, next_rate: 0.1, initial_interval: 1, next_interval: 1, connect_fee: 0, attempt_fee: 0)
    end
    let!(:item) do
      FactoryBot.create(
        :rate_management_pricelist_item,
        :with_pricelist,
        dialpeer: dialpeer,
        detected_dialpeer_ids: [dialpeer.id],
        initial_rate: dialpeer.initial_rate,
        next_rate: dialpeer.next_rate,
        initial_interval: dialpeer.initial_interval,
        next_interval: dialpeer.next_interval,
        connect_fee: dialpeer.connect_fee,
        attempt_fee: dialpeer.attempt_fee,
        currency_id: item_currency_id
      )
    end

    context 'when rate fields and currency are the same' do
      let(:item_currency_id) { dialpeer.currency_id }

      it { is_expected.to be_empty }
    end

    context 'when only currency differs' do
      let(:item_currency_id) { currency.id }

      it { is_expected.to contain_exactly(item) }
    end
  end
end
