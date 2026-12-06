# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.sip_options_probers
# Database name: primary
#
#  id                    :integer(4)       not null, primary key
#  append_headers        :string
#  auth_password         :string
#  auth_realm            :string
#  auth_username         :string
#  contact_uri           :string
#  enabled               :boolean          default(TRUE), not null
#  from_uri              :string
#  interval              :integer(2)       default(60), not null
#  name                  :string           not null
#  route_set             :string           default([]), not null, is an Array
#  ruri_domain           :string           not null
#  ruri_username         :string           not null
#  sip_interface_name    :string
#  to_uri                :string
#  created_at            :timestamptz      not null
#  updated_at            :timestamptz      not null
#  external_id           :bigint(8)
#  node_id               :integer(2)
#  pop_id                :integer(2)
#  sip_schema_id         :integer(2)       default(1), not null
#  transport_protocol_id :integer(2)       default(1), not null
#
# Indexes
#
#  index_class4.sip_options_probers_on_external_id  (external_id) UNIQUE
#  sip_options_probers_name_key                     (name) UNIQUE
#
# Foreign Keys
#
#  sip_options_probers_node_id_fkey                (node_id => nodes.id)
#  sip_options_probers_pop_id_fkey                 (pop_id => pops.id)
#  sip_options_probers_transport_protocol_id_fkey  (transport_protocol_id => transport_protocols.id)
#
FactoryBot.define do
  factory :sip_options_prober, class: 'Equipment::SipOptionsProber' do
    sequence(:name) { |n| "SIP Options Prober #{n}" }
    sequence(:ruri_domain) { |n| "#{n}.sip.com" }
    sequence(:ruri_username) { |n| "username_#{n}" }
    sequence(:external_id) { |n| n }
    pop_id { nil }
    node_id { nil }
    route_set { ['sip:proxy1.example.com;transport=tls', 'sip:proxy2.example.com;transport=tls'] }

    trait :filled do
      node
      pop
      transport_protocol { Equipment::TransportProtocol.take }
      sequence(:sip_interface_name) { |n| "interface_#{n}" }
      sequence(:auth_realm) { |n| "realm#{n}.example.com" }
    end
  end
end
