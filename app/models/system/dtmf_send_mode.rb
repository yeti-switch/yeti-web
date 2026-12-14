# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.dtmf_send_modes
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  dtmf_send_modes_name_key  (name)
#

class System::DtmfSendMode < ApplicationRecord
  self.table_name = 'class4.dtmf_send_modes'

  validates :name, presence: true, uniqueness: true
end
