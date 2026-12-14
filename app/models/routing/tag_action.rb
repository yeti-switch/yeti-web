# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.tag_actions
# Database name: primary
#
#  id   :integer(2)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  tag_actions_name_key  (name)
#

class Routing::TagAction < ApplicationRecord
  self.table_name = 'class4.tag_actions'

  validates :name, presence: true, uniqueness: true

  module CONST
    CLEAR_ID = 1
    REMOVE_ID = 2
    APPEND_ID = 3
    INTERSECTION_ID = 4

    freeze
  end

  def self.clear_action
    find(CONST::CLEAR_ID)
  end

  def display_name
    "#{name} | #{id}"
  end
end
