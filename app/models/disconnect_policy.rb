# frozen_string_literal: true

# == Schema Information
#
# Table name: disconnect_policy
# Database name: primary
#
#  id   :integer(4)       not null, primary key
#  name :string
#
# Unique Constraints
#
#  disconnect_code_policy_name_key  (name)
#

class DisconnectPolicy < ApplicationRecord
  has_many :gateways, dependent: :restrict_with_error, foreign_key: :orig_disconnect_policy_id
  has_many :term_gateways, class_name: 'Gateway', dependent: :restrict_with_error, foreign_key: :term_disconnect_policy_id
  # must stay after the gateway associations: a policy in use is refused before its codes are destroyed
  has_many :policy_codes, class_name: 'DisconnectPolicyCode', dependent: :destroy, foreign_key: :policy_id
  # belongs_to :policy_code

  self.table_name = 'disconnect_policy'

  include WithPaperTrail

  validates :name, presence: true
  validates :name, uniqueness: { allow_blank: false }

  def display_name
    "#{name} | #{id}"
  end

  include Yeti::StateUpdater
  self.state_names = ['translations']
end
