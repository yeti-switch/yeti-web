# frozen_string_literal: true

# == Schema Information
#
# Table name: disconnect_policy
# Database name: primary
#
#  id           :integer(4)       not null, primary key
#  name         :string
#  q850_mode_id :integer(2)       default(0), not null
#
# Unique Constraints
#
#  disconnect_code_policy_name_key  (name)
#

class DisconnectPolicy < ApplicationRecord
  has_many :gateways, dependent: :restrict_with_error, foreign_key: :orig_disconnect_policy_id
  # belongs_to :policy_code

  self.table_name = 'disconnect_policy'

  include WithPaperTrail

  validates :name, presence: true
  validates :name, uniqueness: { allow_blank: false }
  validates :q850_mode_id, inclusion: { in: System::Q850::POLICY_MODES.keys }

  def display_name
    "#{name} | #{id}"
  end

  def q850_mode_name
    System::Q850::POLICY_MODES[q850_mode_id]
  end

  include Yeti::StateUpdater
  self.state_names = ['translations']
end
