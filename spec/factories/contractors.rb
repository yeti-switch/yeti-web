# frozen_string_literal: true

# == Schema Information
#
# Table name: contractors
# Database name: primary
#
#  id                 :integer(4)       not null, primary key
#  address            :string
#  customer           :boolean          not null
#  description        :string
#  enabled            :boolean          not null
#  name               :string           not null
#  phones             :string
#  uuid               :uuid             not null
#  vendor             :boolean          not null
#  external_id        :bigint(8)
#  smtp_connection_id :integer(4)
#
# Foreign Keys
#
#  contractors_smtp_connection_id_fkey  (smtp_connection_id => smtp_connections.id)
#
# Unique Constraints
#
#  contractors_external_id_key  (external_id)
#  contractors_name_unique      (name)
#  contractors_uuid_key         (uuid)
#
FactoryBot.define do
  factory :contractor, class: 'Contractor' do
    sequence(:name) { |n| "contractor#{n}" }
    sequence(:external_id) { |n| n }
    enabled { true }
    vendor { false }
    customer { false }

    factory :customer do
      vendor { false }
      customer { true }
    end

    factory :vendor do
      vendor { true }
      customer { false }
    end
  end
end
