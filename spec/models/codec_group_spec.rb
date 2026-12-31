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
RSpec.describe CodecGroup do
  describe 'validations' do
    subject { codec_group.valid? }

    let(:codec_group) { build(:codec_group, codec_group_codecs: codec_group_codecs) }
    let(:telephone_event) { Codec.find_by!(name: 'telephone-event/8000') }
    let(:always_error) { 'Codec Group must contain at least one codec with condition Always (telephone-event is not counted)' }

    context 'when media codec has condition always' do
      let(:codec_group_codecs) do
        [
          build(:codec_group_codec, codec: telephone_event, priority: 1, condition_id: CodecGroupCodec::CONDITION_SAME_CODEC_ON_OTHER_LEG),
          build(:codec_group_codec, codec_id: 7, priority: 2, condition_id: CodecGroupCodec::CONDITION_ALWAYS),
          build(:codec_group_codec, codec_id: 8, priority: 3, condition_id: CodecGroupCodec::CONDITION_OTHER_LEG_WIDEBAND)
        ]
      end

      it { is_expected.to eq(true) }
    end

    context 'when no codec has condition always' do
      let(:codec_group_codecs) do
        [
          build(:codec_group_codec, codec_id: 7, priority: 1, condition_id: CodecGroupCodec::CONDITION_SAME_CODEC_ON_OTHER_LEG),
          build(:codec_group_codec, codec_id: 8, priority: 2, condition_id: CodecGroupCodec::CONDITION_OTHER_LEG_WIDEBAND)
        ]
      end

      it 'is invalid' do
        expect(subject).to eq(false)
        expect(codec_group.errors[:base]).to include(always_error)
      end
    end

    context 'when only telephone-event has condition always' do
      let(:codec_group_codecs) do
        [
          build(:codec_group_codec, codec: telephone_event, priority: 1, condition_id: CodecGroupCodec::CONDITION_ALWAYS),
          build(:codec_group_codec, codec_id: 7, priority: 2, condition_id: CodecGroupCodec::CONDITION_SAME_CODEC_ON_OTHER_LEG)
        ]
      end

      it 'is invalid' do
        expect(subject).to eq(false)
        expect(codec_group.errors[:base]).to include(always_error)
      end
    end

    context 'when always codec is marked for destruction' do
      let(:codec_group) do
        create(:codec_group, codec_group_codecs: [
                 build(:codec_group_codec, codec_id: 7, priority: 1, condition_id: CodecGroupCodec::CONDITION_ALWAYS),
                 build(:codec_group_codec, codec_id: 8, priority: 2, condition_id: CodecGroupCodec::CONDITION_SAME_CODEC_ON_OTHER_LEG)
               ])
      end

      before do
        always_codec = codec_group.codec_group_codecs.detect { |c| c.codec_id == 7 }
        codec_group.codec_group_codecs_attributes = [{ id: always_codec.id, _destroy: '1' }]
      end

      it 'is invalid' do
        expect(subject).to eq(false)
        expect(codec_group.errors[:base]).to include(always_error)
      end
    end
  end
end
