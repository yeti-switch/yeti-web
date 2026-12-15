# frozen_string_literal: true

# == Schema Information
#
# Table name: disconnect_code_namespace
# Database name: primary
#
#  id   :integer(4)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  disconnect_code_namespace_name_key  (name)
#

class DisconnectCodeNamespace < ApplicationRecord
  self.table_name = 'disconnect_code_namespace'

  validates :name, presence: true, uniqueness: true

  def display_name
    name
  end
end
