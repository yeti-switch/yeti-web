# frozen_string_literal: true

# == Schema Information
#
# Table name: payments
# Database name: primary
#
#  id                     :bigint(8)        not null, primary key
#  amount                 :decimal(, )      not null
#  balance_before_payment :decimal(, )
#  metadata               :jsonb
#  notes                  :string
#  private_notes          :string
#  rolledback_at          :timestamptz
#  uuid                   :uuid             not null
#  created_at             :timestamptz      not null
#  account_id             :integer(4)       not null
#  currency_id            :integer(2)       not null
#  status_id              :integer(2)       default(20), not null
#  type_id                :integer(2)       default(20), not null
#
# Indexes
#
#  payments_account_id_idx  (account_id)
#
# Foreign Keys
#
#  payments_account_id_fkey   (account_id => accounts.id)
#  payments_currency_id_fkey  (currency_id => currencies.id)
#
# Unique Constraints
#
#  payments_uuid_key  (uuid)
#
FactoryBot.define do
  factory :payment, class: 'Payment' do
    amount { 10 }
    association :account
    notes { 'notes text' }
    private_notes { 'private notes' }
    status_id { Payment::CONST::STATUS_ID_COMPLETED }
    type_id { Payment::CONST::TYPE_ID_MANUAL }

    after(:create) do |record| # rubocop:disable Style/SymbolProc
      record.reload # to populate uuid
    end

    trait :completed do
      status_id { Payment::CONST::STATUS_ID_COMPLETED }
    end

    trait :pending do
      type_id { Payment::CONST::TYPE_ID_CRYPTOMUS }
      status_id { Payment::CONST::STATUS_ID_PENDING }
      metadata { { 'usdt_rate' => 1.0 } }
    end

    trait :canceled do
      type_id { Payment::CONST::TYPE_ID_CRYPTOMUS }
      status_id { Payment::CONST::STATUS_ID_CANCELED }
      metadata { { 'usdt_rate' => 1.0 } }
    end

    trait :rolled_back do
      status_id { Payment::CONST::STATUS_ID_ROLLED_BACK }
    end

    trait :cryptomus_completed do
      type_id { Payment::CONST::TYPE_ID_CRYPTOMUS }
      status_id { Payment::CONST::STATUS_ID_COMPLETED }
      metadata { { 'usdt_rate' => 1.0, 'merchant_amount' => 10.0 } }
    end
  end
end
