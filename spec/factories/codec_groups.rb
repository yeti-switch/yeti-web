# frozen_string_literal: true

# == Schema Information
#
# Table name: codec_groups
# Database name: primary
#
#  id    :integer(4)       not null, primary key
#  name  :string           not null
#  ptime :integer(2)
#
# Unique Constraints
#
#  codec_groups_name_key  (name)
#
FactoryBot.define do
  factory :codec_group, class: 'CodecGroup' do
    sequence(:name) { |n| "codec_group#{n}" }
    codec_group_codecs do
      [
        build(:codec_group_codec, codec_id: 6, priority: 1),
        build(:codec_group_codec, codec_id: 7, priority: 2)
      ]
    end
  end
end
