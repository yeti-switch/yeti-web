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
RSpec.describe Codec do
  describe '.payload_names' do
    subject { described_class.payload_names }

    before do
      described_class.create!(id: 9001, name: 'TEST/16000')
      described_class.create!(id: 9002, name: 'TEST/48000/2')
    end

    it 'returns unique lowercase names without clock rate' do
      expect(subject).to include('pcmu', 'telephone-event')
      expect(subject.count('test')).to eq(1)
      expect(subject).to eq(subject.sort)
    end
  end
end
