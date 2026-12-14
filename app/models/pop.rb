# frozen_string_literal: true

# == Schema Information
#
# Table name: pops
# Database name: primary
#
#  id   :integer(4)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  pop_name_key  (name)
#

class Pop < ApplicationRecord
  self.primary_key = 'id'

  has_many :nodes, dependent: :restrict_with_error
  has_many :customer_auths, class_name: 'CustomersAuth', foreign_key: :pop_id, dependent: :restrict_with_error
  has_many :gateways, class_name: 'Gateway', foreign_key: :pop_id, dependent: :restrict_with_error

  include WithPaperTrail

  validates :id, :name, uniqueness: true
  validates :id, :name, presence: true

  def display_name
    "#{name} | #{id}"
  end
end
