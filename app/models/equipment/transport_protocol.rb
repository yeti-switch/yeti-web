# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.transport_protocols
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  transport_protocols_name_key  (name)
#

class Equipment::TransportProtocol < ApplicationRecord
  self.table_name = 'class4.transport_protocols'

  validates :name, presence: true, uniqueness: true

  def display_name
    name
  end
end
