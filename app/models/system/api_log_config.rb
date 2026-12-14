# frozen_string_literal: true

# == Schema Information
#
# Table name: sys.api_log_config
# Database name: primary
#
#  id         :integer(4)       not null, primary key
#  controller :string           not null
#
# Unique Constraints
#
#  api_log_config_controller_key  (controller)
#

class System::ApiLogConfig < ApplicationRecord
  self.table_name = 'sys.api_log_config'

  include WithPaperTrail

  validates :controller, presence: true, uniqueness: true
end
