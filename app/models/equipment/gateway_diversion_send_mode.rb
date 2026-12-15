# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.gateway_diversion_send_modes
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  gateway_diversion_send_modes_name_key  (name)
#
class Equipment::GatewayDiversionSendMode < ApplicationRecord
  self.table_name = 'class4.gateway_diversion_send_modes'

  validates :name, presence: true, uniqueness: true
end
