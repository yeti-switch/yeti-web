# frozen_string_literal: true

# == Schema Information
#
# Table name: codec_group_codecs
# Database name: primary
#
#  id                   :integer(4)       not null, primary key
#  dynamic_payload_type :integer(4)
#  format_parameters    :string
#  priority             :integer(4)       default(100), not null
#  codec_group_id       :integer(4)       not null
#  codec_id             :integer(4)       not null
#  condition_id         :integer(2)       default(1), not null
#
# Foreign Keys
#
#  codec_group_codecs_codec_group_id_fkey  (codec_group_id => codec_groups.id)
#  codec_group_codecs_codec_id_fkey        (codec_id => codecs.id)
#
# Unique Constraints
#
#  codec_group_codecs_codec_group_id_codec_id_key  (codec_group_id, codec_id)
#  codec_group_codecs_codec_group_id_priority_key  (codec_group_id, priority)
#

class CodecGroupCodec < ApplicationRecord
  belongs_to :codec_group
  belongs_to :codec

  CONDITION_ALWAYS = 1
  CONDITION_SAME_CODEC_ON_OTHER_LEG = 2
  CONDITION_OTHER_LEG_WIDEBAND = 4
  CONDITIONS = {
    CONDITION_ALWAYS => 'Always',
    CONDITION_SAME_CODEC_ON_OTHER_LEG => 'Same codec exists on other leg',
    CONDITION_OTHER_LEG_WIDEBAND => 'Other leg has wideband codecs'
  }.freeze

  include WithPaperTrail

  validates :priority, uniqueness: { scope: [:codec_group_id] }
  validates :priority, numericality: true
  validates :codec_id, uniqueness: { scope: [:codec_group_id] }
  validates :codec, :codec_group, presence: true
  validates :condition_id, inclusion: { in: CONDITIONS.keys }, allow_nil: false
  validates :dynamic_payload_type, numericality: { greater_than: 95, less_than: 128, allow_nil: true, only_integer: true }

  def display_name
    "#{id} #{codec.name}"
  end

  def condition_name
    CONDITIONS[condition_id]
  end

  include Yeti::StateUpdater
  self.state_names = ['codec_groups']
end
