# frozen_string_literal: true

# == Schema Information
#
# Table name: sys.sensor_levels
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  sensor_levels_name_key  (name)
#

class System::SensorLevel < ApplicationRecord
  self.table_name = 'sys.sensor_levels'

  validates :name, presence: true, uniqueness: true
end
