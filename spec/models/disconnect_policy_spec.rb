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
RSpec.describe DisconnectPolicy, type: :model do
  it { is_expected.to validate_inclusion_of(:q850_mode_id).in_array(System::Q850::POLICY_MODES.keys) }

  describe '.create' do
    subject { described_class.create!(name: 'test', q850_mode_id: System::Q850::MODE_GENERATE) }

    include_examples :increments_system_state, 'translations'

    it 'has Q.850 mode name' do
      expect(subject.q850_mode_name).to eq System::Q850::POLICY_MODES[System::Q850::MODE_GENERATE]
    end
  end

  it 'uses global Q.850 mode by default' do
    expect(described_class.new.q850_mode_id).to eq System::Q850::MODE_INHERIT
  end
end
