# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.registrations
# Database name: primary
#
#  id                    :integer(4)       not null, primary key
#  auth_password         :string
#  auth_realm            :string
#  auth_user             :string
#  contact               :string
#  display_username      :string
#  domain                :string
#  enabled               :boolean          default(TRUE), not null
#  expire                :integer(4)
#  force_expire          :boolean          default(FALSE), not null
#  max_attempts          :integer(2)
#  name                  :string           not null
#  retry_delay           :integer(2)       default(5), not null
#  route_set             :string           default([]), not null, is an Array
#  sip_interface_name    :string
#  username              :string           not null
#  node_id               :integer(4)
#  pop_id                :integer(4)
#  sip_schema_id         :integer(2)       default(1), not null
#  transport_protocol_id :integer(2)       default(1), not null
#
# Foreign Keys
#
#  registrations_node_id_fkey                (node_id => nodes.id)
#  registrations_pop_id_fkey                 (pop_id => pops.id)
#  registrations_transport_protocol_id_fkey  (transport_protocol_id => transport_protocols.id)
#
# Unique Constraints
#
#  registrations_name_key  (name)
#

class Equipment::Registration < ApplicationRecord
  self.table_name = 'class4.registrations'

  SIP_SCHEMA_SIP = 1
  SIP_SCHEMA_SIPS = 2
  SIP_SCHEMAS = {
    SIP_SCHEMA_SIP => 'sip',
    SIP_SCHEMA_SIPS => 'sips'
  }.freeze

  belongs_to :transport_protocol, class_name: 'Equipment::TransportProtocol', foreign_key: :transport_protocol_id
  belongs_to :pop, optional: true
  belongs_to :node, optional: true

  validates :name, uniqueness: { allow_blank: false }
  validates :name, :domain, :username, :retry_delay, :transport_protocol, :sip_schema_id, presence: true

  # validates_format_of :contact, :with => /\Asip:(.*)\z/
  validates :contact, format: URI::DEFAULT_PARSER.make_regexp(%w[sip])

  validates :retry_delay, numericality: { greater_than: 0, less_than_or_equal_to: PG_MAX_SMALLINT, allow_nil: false, only_integer: true }
  validates :max_attempts, numericality: { greater_than: 0, less_than_or_equal_to: PG_MAX_SMALLINT, allow_nil: true, only_integer: true }
  validates :sip_schema_id, inclusion: { in: SIP_SCHEMAS.keys }, allow_nil: false

  before_validation do
    self.auth_realm = auth_realm&.strip.presence
  end

  include WithPaperTrail

  def display_name
    "#{name} | #{id}"
  end

  def sip_schema_name
    SIP_SCHEMAS[sip_schema_id]
  end

  def route_set=(value)
    value = value.split("\r\n").map(&:strip).reject(&:blank?) if value.is_a? String
    self[:route_set] = value
  end

  include Yeti::ResourceStatus
  include Yeti::StateUpdater
  self.state_names = ['registrations']
end
