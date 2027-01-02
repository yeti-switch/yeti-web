# frozen_string_literal: true

RSpec.describe 'TX stream index', type: :feature do
  include_context :login_as_admin
  let(:index_path) { rtp_tx_streams_path }
  let(:index_page) { ActiveAdminPages::RtpTxStreamsIndexPage.new }

  describe 'index' do
    it 'n+1 checks' do
      st = create_list(:tx_stream, 2)
      visit rtp_tx_streams_path
      st.each do |s|
        expect(index_page.table.row(s.id)).to have_cell(:id, exact_text: s.id.to_s)
      end
    end
  end

  describe 'filter' do
    subject { click_button :Filter }

    let(:record_attrs) { {} }
    let!(:record) { FactoryBot.create(:tx_stream, record_attrs) }
    let!(:second_record) { FactoryBot.create(:tx_stream) }

    context 'by TX_SSRC' do
      context 'when "Equals" option of filter is selected' do
        let(:filter_value) { 123 }
        let(:record_attrs) { { tx_ssrc: filter_value } }

        before { visit rtp_tx_streams_path(q: { tx_ssrc_equals: filter_value }) }

        it 'should render filtered records only' do
          subject

          expect(page).to have_http_status :ok
          expect(index_page.filters.filter(:tx_ssrc)).to have_value(filter_value.to_s, predicate: :equals)
          expect(index_page.filters.filter(:tx_ssrc)).to have_no_value(filter_value.to_s, predicate: :hex)
          expect(index_page.table).to have_rows count: 1
          expect(index_page.table.row(record.id)).to have_cell(:id, exact_text: record.id.to_s)
          expect(page).to have_field 'Tx ssrc', with: filter_value.to_s
          expect(record).to have_attributes tx_ssrc: filter_value
          expect(second_record).not_to have_attributes tx_ssrc: filter_value
        end
      end

      context 'when "Hex" option of filter is selected' do
        let(:hex_filter_value) { '0x123345' }
        let(:filter_value) { 1_192_773 }
        let(:record_attrs) { { tx_ssrc: filter_value } }

        before { visit rtp_tx_streams_path(q: { tx_ssrc_hex: hex_filter_value }) }

        it 'should render filtered records only' do
          subject

          expect(page).to have_http_status :ok
          expect(index_page.filters.filter(:tx_ssrc)).to have_no_value(hex_filter_value, predicate: :equals)
          expect(index_page.filters.filter(:tx_ssrc)).to have_value(hex_filter_value, predicate: :hex)
          expect(index_page.table).to have_rows count: 1
          expect(index_page.table.row(record.id)).to have_cell(:id, exact_text: record.id.to_s)
          expect(page).to have_field 'Tx ssrc', with: hex_filter_value
          expect(hex_filter_value.hex).to eq filter_value
          expect(record).to have_attributes tx_ssrc: filter_value
          expect(second_record).not_to have_attributes tx_ssrc: filter_value
        end
      end
    end

    { tx_payloads_transcoded: 'Tx payloads transcoded', tx_payloads_relayed: 'Tx payloads relayed' }.each do |column, label|
      context "by #{label}" do
        let(:record_attrs) { { column => %w[g721 g723] } }

        before { visit rtp_tx_streams_path }

        it 'should render records with any of selected payloads only' do
          select 'g723', from: label
          select 'gsm', from: label
          subject

          expect(page).to have_http_status :ok
          expect(index_page.table).to have_rows count: 1
          expect(index_page.table.row(record.id)).to have_cell(:id, exact_text: record.id.to_s)
          expect(page).to have_select label, selected: %w[g723 gsm]
        end
      end
    end
  end
end
