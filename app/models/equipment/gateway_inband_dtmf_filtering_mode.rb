# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.gateway_inband_dtmf_filtering_modes
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  gateway_inband_dtmf_filtering_modes_name_key  (name)
#

class Equipment::GatewayInbandDtmfFilteringMode < ApplicationRecord
  self.table_name = 'class4.gateway_inband_dtmf_filtering_modes'

  validates :name, presence: true, uniqueness: true
end
