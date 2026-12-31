# frozen_string_literal: true

# == Schema Information
#
# Table name: codecs
# Database name: primary
#
#  id   :integer(4)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  codecs_name_key  (name)
#

class Codec < ApplicationRecord
  has_many :codec_group_codecs
  has_many :codec_groups

  TELEPHONE_EVENT_IDS = [6].freeze

  validates :name, presence: true, uniqueness: true
end
