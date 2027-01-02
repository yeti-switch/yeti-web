# frozen_string_literal: true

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
