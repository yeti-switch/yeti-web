# frozen_string_literal: true

# == Schema Information
#
# Table name: billing.service_types
# Database name: primary
#
#  id                 :integer(2)       not null, primary key
#  force_renew        :boolean          default(FALSE), not null
#  name               :string           not null
#  provisioning_class :string
#  ui_type            :string
#  variables          :jsonb
#
# Unique Constraints
#
#  service_types_name_key  (name)
#
FactoryBot.define do
  factory :service_type, class: 'Billing::ServiceType' do
    sequence(:name) { |n| "Service Type #{n}" }
    provisioning_class { 'Billing::Provisioning::Logging' }
    variables { { 'foo' => 'bar' } }
    ui_type { 'phone_systems' }
  end
end
