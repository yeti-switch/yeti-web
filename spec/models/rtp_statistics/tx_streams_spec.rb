# frozen_string_literal: true

RSpec.describe RtpStatistics::TxStream do
  describe 'scope' do
    subject { described_class.public_send(scope_name, scope_value) }

    let(:record_attrs) { {} }
    let!(:record) { FactoryBot.create(:tx_stream, record_attrs) }
    let!(:records) { FactoryBot.create_list(:tx_stream, 2) }
    let(:scope_name) { :all }
    let(:scope_value) { '' }

    describe '.tx_ssrc_hex' do
      let(:scope_name) { :tx_ssrc_hex }
      let(:record_attrs) { { tx_ssrc: '123' } }

      context 'when value is empty string' do
        let(:scope_value) { '' }

        it 'should NOT include record in scope' do
          expect(subject).not_to include(record)
        end
      end

      context 'when value is string' do
        let(:scope_value) { 'string' }

        it 'should NOT include record in scope' do
          expect(subject).not_to include(record)
        end
      end

      context 'when value is Hexadecimal' do
        let(:scope_value) { '007B' }

        it 'should include record in scope' do
          expect(subject).to include(record)
        end
      end

      context 'when value is Decimal' do
        let(:scope_value) { '123' }
        let(:record_attrs) { { tx_ssrc: '123' } }

        it 'should NOT include record in scope' do
          expect(subject).not_to include(record)
        end
      end
    end

    describe '.local_host_within' do
      let(:scope_name) { :local_host_within }
      let(:record_attrs) { { local_host: '194.28.167.87' } }

      [['194.28.167.87', true], ['194.28.167.0/24', true], ['194.28.168.0/24', false], ['not an ip', false]].each do |value, included|
        context "when value is #{value.inspect}" do
          let(:scope_value) { value }

          it { included ? is_expected.to(contain_exactly(record)) : is_expected.to(be_empty) }
        end
      end
    end

    %i[tx_payloads_transcoded tx_payloads_relayed].each do |column|
      describe ".#{column}_include" do
        let(:scope_name) { :"#{column}_include" }
        let(:record_attrs) { { column => %w[g722 l16] } }

        before do
          FactoryBot.create(:tx_stream, column => [])
          FactoryBot.create(:tx_stream, column => nil)
        end

        [
          ['g722', true],
          ['l16', true],
          ['g72', false],
          ['g723', false],
          ['', false]
        ].each do |value, included|
          context "when value is #{value.inspect}" do
            let(:scope_value) { value }

            it { included ? is_expected.to(contain_exactly(record)) : is_expected.to(be_empty) }
          end
        end

        it 'accepts several values the way ransack passes them' do
          expect(described_class.ransack(scope_name => ['', 'g722', 'g723']).result).to contain_exactly(record)
        end
      end
    end
  end
end
