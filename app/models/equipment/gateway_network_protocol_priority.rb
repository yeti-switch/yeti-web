# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.gateway_network_protocol_priorities
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  gateway_network_protocol_priorities_name_key  (name)
#

class Equipment::GatewayNetworkProtocolPriority < ApplicationRecord
  self.table_name = 'class4.gateway_network_protocol_priorities'

  validates :name, presence: true, uniqueness: true
end
