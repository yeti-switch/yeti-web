# frozen_string_literal: true

# == Schema Information
#
# Table name: admin_users
# Database name: primary
#
#  id                     :integer(4)       not null, primary key
#  allowed_ips            :inet             is an Array
#  current_sign_in_at     :timestamptz
#  current_sign_in_ip     :string(255)
#  enabled                :boolean          default(TRUE)
#  encrypted_password     :string(255)      default(""), not null
#  last_sign_in_at        :timestamptz
#  last_sign_in_ip        :string(255)
#  oidc_raw_info          :jsonb
#  per_page               :jsonb            not null
#  provider               :string
#  remember_created_at    :timestamptz
#  reset_password_sent_at :timestamptz
#  reset_password_token   :string(255)
#  roles                  :string           not null, is an Array
#  saved_filters          :json             not null
#  saved_sortings         :jsonb            not null
#  sign_in_count          :integer(4)       default(0)
#  uid                    :string
#  username               :string           not null
#  visible_columns        :json             not null
#  created_at             :timestamptz      not null
#  updated_at             :timestamptz      not null
#
# Indexes
#
#  admin_users_username_idx                   (username) UNIQUE
#  index_admin_users_on_provider_and_uid      (provider,uid) UNIQUE WHERE ((provider IS NOT NULL) AND (uid IS NOT NULL))
#  index_admin_users_on_reset_password_token  (reset_password_token) UNIQUE
#
# Unique Constraints
#
#  admin_users_username_key  (username)
#
FactoryBot.define do
  factory :admin_user, class: 'AdminUser' do
    sequence(:username) { |n| "admin#{n}" }
    sequence(:email) { |n| "admin#{n}@example.com" }
    password { '111111' }
    roles { ['user'] }

    trait :filled do
      association :billing_contact, factory: :contact, contractor: nil
    end
  end
end
