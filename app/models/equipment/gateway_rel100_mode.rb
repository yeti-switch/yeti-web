# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.gateway_rel100_modes
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  gateway_rel100_modes_name_key  (name)
#

class Equipment::GatewayRel100Mode < ApplicationRecord
  self.table_name = 'class4.gateway_rel100_modes'

  validates :name, presence: true, uniqueness: true
end
