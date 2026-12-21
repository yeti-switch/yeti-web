# frozen_string_literal: true

RSpec.describe CodecGroupCodec do
  subject { record.tap(&:valid?).errors[:format_parameters] }

  # spec/fixtures/codecs.yml has no AMR; the ids are those of db/seeds/main/class4.sql
  before do
    Codec.find_or_create_by!(id: 22, name: 'AMR/8000')
    Codec.find_or_create_by!(id: 23, name: 'AMR-WB/16000')
    Codec.find_or_create_by!(id: 29, name: 'EVS/16000')
  end

  let(:codec_group) { FactoryBot.create(:codec_group) }
  let(:record) { described_class.new(codec_group: codec_group, codec: codec, priority: 50, format_parameters: fmtp) }

  context 'with AMR' do
    let(:codec) { Codec.find_by!(name: 'AMR/8000') }

    [
      nil, '', 'octet-align=1', 'mode-set=0,2,4,7', 'mode-set=0, 2, 4, 7; octet-align=0',
      'mode-change-period=2; mode-change-capability=2; mode-change-neighbor=1', 'max-red=0',
      'crc=0', 'channels=1', 'channels=2', 'channels=6', 'x-vendor=1'
    ].each do |ok|
      context "with #{ok.inspect}" do
        let(:fmtp) { ok }

        it { is_expected.to be_empty }
      end
    end

    {
      'octet-align=2' => 'octet-align must be 0 or 1',
      'mode-set=8' => 'mode-set must list modes 0-7',
      'mode-set=' => 'mode-set must list modes 0-7',
      'mode-set=a' => 'mode-set must list modes 0-7',
      'mode-change-period=3' => 'mode-change-period must be 1 or 2',
      'crc=1; octet-align=1' => 'crc is not supported by SEMS',
      'robust-sorting=1' => 'robust-sorting is not supported by SEMS',
      'interleaving=4' => 'interleaving is not supported by SEMS',
      'channels=7' => 'channels must be 1-6',
      'channels=0' => 'channels must be 1-6',
      'max-red=x' => 'max-red must be 0-65535 (ms)',
      'octet-align=1; octet-align=0' => 'octet-align is given twice'
    }.each do |bad, msg|
      context "with #{bad.inspect}" do
        let(:fmtp) { bad }

        it { is_expected.to include(msg) }
      end
    end
  end

  context 'with AMR-WB' do
    let(:codec) { Codec.find_by!(name: 'AMR-WB/16000') }

    context 'with mode 8' do
      let(:fmtp) { 'mode-set=0,1,2,8' }

      it { is_expected.to be_empty }
    end

    context 'with mode 9' do
      let(:fmtp) { 'mode-set=9' }

      it { is_expected.to include('mode-set must list modes 0-8') }
    end
  end

  context 'with EVS' do
    let(:codec) { Codec.find_by!(name: 'EVS/16000') }

    [
      nil, 'br=13.2-24.4; bw=nb-swb; max-red=0', 'br=24.4;bw=swb', 'br=5.9-128; bw=nb-fb; cmr=1; dtx=0',
      'evs-mode-switch=1; mode-set=0,2,4,7', 'hf-only=1; ch-aw-recv=3', 'ch-send=2; ch-recv=2', 'channels=2',
      'br-send=9.6; br-recv=24.4; bw=wb'
    ].each do |ok|
      context "with #{ok.inspect}" do
        let(:fmtp) { ok }

        it { is_expected.to be_empty }
      end
    end

    {
      'br=13' => 'br must be a bit rate or a range of two',
      'br=24.4-13.2' => 'br must be a bit rate or a range of two',
      'bw=xb' => 'bw must be one of',
      'br=128; bw=nb' => 'no bit rate in 128 is allowed with bandwidth nb (TS 26.445 Table A.6)',
      'br=13.2; br-send=24.4' => 'br-send must equal br when both are given',
      'dtx=2' => 'dtx must be 0 or 1',
      'cmr=2' => 'cmr must be -1, 0 or 1',
      'ch-aw-recv=4' => 'ch-aw-recv must be -1, 0, 2, 3, 5 or 7',
      'ch-send=7' => 'ch-send must be 1-6',
      'mode-set=9' => 'mode-set must be a list of AMR-WB modes 0..8, e.g. 0,2,4,7',
      'ptime=20' => 'ptime belongs in a=ptime',
      'foo=1' => 'unknown EVS parameter foo (TS 26.445 A.3.1)',
      'dtx=1; dtx=0' => 'dtx given twice'
    }.each do |bad, msg|
      context "with #{bad.inspect}" do
        let(:fmtp) { bad }

        it { is_expected.to include(a_string_including(msg)) }
      end
    end
  end

  context 'with a codec without rules' do
    let(:codec) { Codec.find_by!(name: 'PCMA/8000') }
    let(:fmtp) { 'anything=at all' }

    it { is_expected.to be_empty }
  end
end
