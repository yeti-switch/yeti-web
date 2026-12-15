# frozen_string_literal: true

# == Schema Information
#
# Table name: dns.dns_zones
# Database name: primary
#
#  id        :integer(2)       not null, primary key
#  expire    :integer(4)       default(1209600), not null
#  minimum   :integer(4)       default(300), not null
#  name      :string           not null
#  refresh   :integer(4)       default(600), not null
#  retry     :integer(4)       default(600), not null
#  serial    :bigint(8)        default(0), not null
#  soa_mname :string           not null
#  soa_rname :string           not null
#
# Unique Constraints
#
#  dns_zones_name_key  (name)
#
FactoryBot.define do
  factory :dns_zone, class: 'Equipment::Dns::Zone' do
    sequence(:name) { |n| "zone#{n}.tld" }
    soa_rname { 'admin.example.com' }
    soa_mname { 'ns1.example.com' }
  end
end
