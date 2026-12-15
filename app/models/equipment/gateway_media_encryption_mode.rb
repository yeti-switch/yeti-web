# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.gateway_media_encryption_modes
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  gateway_media_encryption_modes_name_key  (name)
#

class Equipment::GatewayMediaEncryptionMode < ApplicationRecord
  self.table_name = 'class4.gateway_media_encryption_modes'

  validates :name, presence: true, uniqueness: true
end
