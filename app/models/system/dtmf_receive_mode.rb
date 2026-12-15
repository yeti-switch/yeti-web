# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.dtmf_receive_modes
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  dtmf_receive_modes_name_key  (name)
#

class System::DtmfReceiveMode < ApplicationRecord
  self.table_name = 'class4.dtmf_receive_modes'

  validates :name, presence: true, uniqueness: true
end
