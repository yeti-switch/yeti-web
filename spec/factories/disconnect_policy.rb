# frozen_string_literal: true

# == Schema Information
#
# Table name: disconnect_policy
# Database name: primary
#
#  id           :integer(4)       not null, primary key
#  name         :string
#  q850_mode_id :integer(2)       default(0), not null
#
# Unique Constraints
#
#  disconnect_code_policy_name_key  (name)
#

FactoryBot.define do
  factory :disconnect_policy, class: 'DisconnectPolicy' do
    sequence(:name) { |n| "disconnect_policy#{n}" }

    trait :filled do
      gateways { build_list :gateway, 2 }
    end
  end
end
