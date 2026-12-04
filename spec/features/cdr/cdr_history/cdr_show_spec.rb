# frozen_string_literal: true

RSpec.describe 'CDR show', type: :feature do
  subject do
    visit cdr_path(id: cdr.id)
  end

  include_context :login_as_admin
  include_context :clean_cdr_db
  include_context :init_routing_tag_collection

  let(:show_page) { ActiveAdminPages::CdrsShowPage.new }
  let!(:cdr) do
    create(:cdr, :with_id, cdr_attrs)
  end
  let(:cdr_attrs) do
    {
      time_start: 1.hour.ago.utc,
      routing_tag_ids: [tag_ua.id, tag_us.id]
    }
  end

  it 'shows CDR with correct attributes' do
    subject
    expect(show_page.attempts_table).to have_rows(count: 1)
    expect(show_page.general_attributes_table).to have_row(:id, exact_text: cdr.id.to_s)
    expect(show_page.routing_attributes_table.value(:routing_tags).split).to match_array([tag_ua.name, tag_us.name])
    expect(show_page.routing_attributes_table).to have_status_tag(:routing_tags, tag_ua.name, type: 'ok')
    expect(show_page.routing_attributes_table).to have_status_tag(:routing_tags, tag_us.name, type: 'ok')
  end

  it 'shows attempts table' do
    subject
    expect(show_page.attempts_table).to have_rows(count: 1)
    row = show_page.attempts_table.rows.first
    expect(row).to have_cell(:id, exact_text: cdr.id.to_s)
    expect(row.cell(:routing_tags).text.split).to match_array([tag_ua.name, tag_us.name])
    expect(row).to have_status_tag(:routing_tags, tag_ua.name, type: 'ok')
    expect(row).to have_status_tag(:routing_tags, tag_us.name, type: 'ok')
  end

  it 'does not have link to create new cdr' do
    subject
    expect(show_page.routing_attributes_table).to have_row(:routing_tags)
    within(show_page.action_items.root_element) do
      expect(page).to have_no_link(href: '/cdrs/new')
    end
  end

  context 'when CDR has no routing tags' do
    let(:cdr_attrs) do
      super().merge routing_tag_ids: []
    end

    it 'shows CDR with correct attributes' do
      subject
      expect(show_page.attempts_table).to have_rows(count: 1)
      expect(show_page.general_attributes_table).to have_row(:id, exact_text: cdr.id.to_s)
      expect(show_page.routing_attributes_table).to have_row(:routing_tags, exact_text: 'Empty')
      within(show_page.routing_attributes_table.row(:routing_tags)) do
        expect(page).to have_selector('.empty', exact_text: 'Empty') # no page object for the empty marker
      end
    end

    it 'shows attempts table' do
      subject
      expect(show_page.attempts_table).to have_rows(count: 1)
      row = show_page.attempts_table.rows.first
      expect(row).to have_cell(:id, exact_text: cdr.id.to_s)
      expect(row).to have_cell(:routing_tags, exact_text: '')
    end
  end

  context 'when CDR has not recognized routing tag' do
    let(:cdr_attrs) do
      super().merge routing_tag_ids: [tag_ua.id, 9454, tag_us.id]
    end

    it 'shows CDR with correct attributes' do
      subject
      expect(show_page.attempts_table).to have_rows(count: 1)
      expect(show_page.general_attributes_table).to have_row(:id, exact_text: cdr.id.to_s)
      expect(show_page.routing_attributes_table.value(:routing_tags).split).to match_array([tag_ua.name, '9454', tag_us.name])
      expect(show_page.routing_attributes_table).to have_status_tag(:routing_tags, tag_ua.name, type: 'ok')
      expect(show_page.routing_attributes_table).to have_status_tag(:routing_tags, '9454', type: 'no')
      expect(show_page.routing_attributes_table).to have_status_tag(:routing_tags, tag_us.name, type: 'ok')
    end

    it 'shows attempts table' do
      subject
      expect(show_page.attempts_table).to have_rows(count: 1)
      row = show_page.attempts_table.rows.first
      expect(row).to have_cell(:id, exact_text: cdr.id.to_s)
      expect(row.cell(:routing_tags).text.split).to match_array([tag_ua.name, '9454', tag_us.name])
      expect(row).to have_status_tag(:routing_tags, tag_ua.name, type: 'ok')
      expect(row).to have_status_tag(:routing_tags, '9454', type: 'no')
      expect(row).to have_status_tag(:routing_tags, tag_us.name, type: 'ok')
    end
  end

  context 'when CDR has attempts' do
    let(:cdr_attrs) do
      super().merge local_tag: 'some-local-tag', routing_attempt: 3, routing_tag_ids: [1234]
    end
    let!(:cdr_attempts) do
      [
        cdr,
        create(:cdr, :with_id, **cdr_attrs, routing_attempt: 2, routing_tag_ids: [tag_us.id]),
        create(:cdr, :with_id, **cdr_attrs, routing_attempt: 1, routing_tag_ids: [tag_ua.id])
      ]
    end

    it 'shows attempts table' do
      subject
      expect(show_page.attempts_table).to have_rows(count: 3)
      rows = show_page.attempts_table.rows
      expect(rows[0]).to have_cell(:id, exact_text: cdr_attempts.first.id.to_s)
      expect(rows[0]).to have_cell(:routing_tags, exact_text: '1234')
      expect(rows[1]).to have_cell(:id, exact_text: cdr_attempts.second.id.to_s)
      expect(rows[1]).to have_cell(:routing_tags, exact_text: tag_us.name)
      expect(rows[2]).to have_cell(:id, exact_text: cdr_attempts.third.id.to_s)
      expect(rows[2]).to have_cell(:routing_tags, exact_text: tag_ua.name)
    end
  end

  context 'when CDR has dump file', js: true do
    let(:cdr_attrs) { super().merge(local_tag: 'some_local_tag', dump_level_id: 1, node_id: 25) }

    before do
      allow_any_instance_of(Cdr::CdrPolicy).to receive(:dump?).and_return(true)
    end

    it 'should setup X-Accel-Redirect header' do
      expect(Cdr::DownloadPcap).to receive(:call).with(cdr:, response_object: be_present, stream_writer: be_present).and_call_original

      subject

      click_on 'SIP trace'
      expect(response_headers['X-Accel-Redirect']).to eq('/dump/some_local_tag_25.pcap')
    end

    context 'when s3 storage is configured' do
      before do
        allow(YetiConfig).to receive(:s3_storage).and_return(
          OpenStruct.new(
            endpoint: 'http::some_example_s3_storage_url',
            pcap: OpenStruct.new(bucket: 'test-pcap-bucket', prefix: 'dump'),
            call_record: OpenStruct.new(bucket: 'test-call-record-bucket')
          )
        )

        allow(S3AttachmentWrapper).to receive(:stream_to!).and_yield('dummy data')
      end

      it 'should download dump pcap file from S3' do
        expect(Cdr::DownloadPcap).to receive(:call).with(cdr:, response_object: be_present, stream_writer: be_present).and_call_original

        subject

        click_on 'SIP trace'
        expect(response_headers['Content-Disposition']).to eq('attachment; filename="some_local_tag_25.pcap"')
        expect(response_headers['Content-Type']).to eq('application/octet-stream')
        expect(page.current_path).to eq(cdr_path(id: cdr.id))
      end
    end

    context 'when Cdr::DownloadPcap::Error raised' do
      before do
        allow(Cdr::DownloadPcap).to receive(:call).and_raise(Cdr::DownloadPcap::Error, 'Some error occurred')
      end

      it 'shows an error message' do
        subject

        click_on 'SIP trace'
        expect(show_page.flashes).to have_flash(:error, 'Some error occurred')
      end
    end

    context 'when any other error raised' do
      before do
        allow(Cdr::DownloadPcap).to receive(:call).and_raise(StandardError, 'Some error occurred')
      end

      it 'shows an error message' do
        subject

        click_on 'SIP trace'
        expect(show_page.flashes).to have_flash(:error, 'An unexpected error occurred: Some error occurred')
      end
    end
  end

  context 'when CDR has record file file', js: true do
    let(:cdr_attrs) { super().merge(local_tag: 'some_local_tag', audio_recorded: true, duration: 3) }

    before do
      allow_any_instance_of(Cdr::CdrPolicy).to receive(:download_call_record?).and_return(true)
    end

    it 'should setup X-Accel-Redirect header' do
      subject

      click_on 'Call record'
      expect(response_headers['X-Accel-Redirect']).to eq('/record/some_local_tag.mp3')
      expect(response_headers['Content-Type']).to eq('audio/mpeg')
    end

    context 'when s3 storage is configured' do
      before do
        allow(YetiConfig).to receive(:s3_storage).and_return(
          OpenStruct.new(
            endpoint: 'http::some_example_s3_storage_url',
            pcap: OpenStruct.new(bucket: 'test-pcap-bucket'),
            call_record: OpenStruct.new(bucket: 'test-call-record-bucket')
          )
        )

        allow(S3AttachmentWrapper).to receive(:stream_to!).and_yield('dummy data')
      end

      it 'should download call record file from S3' do
        expect(Cdr::DownloadCallRecord).to receive(:call).with(cdr:, response_object: be_present, stream_writer: be_present).and_call_original

        subject

        click_on 'Call record'
        expect(response_headers['Content-Disposition']).to eq('attachment; filename="some_local_tag.mp3"')
        expect(response_headers['Content-Type']).to eq('application/octet-stream')
        expect(page.current_path).to eq(cdr_path(id: cdr.id))
      end
    end

    context 'when Cdr::DownloadCallRecord::Error raised' do
      before do
        allow(Cdr::DownloadCallRecord).to receive(:call).and_raise(Cdr::DownloadCallRecord::Error, 'Some error occurred')
      end

      it 'shows an error message' do
        subject

        click_on 'Call record'
        expect(show_page.flashes).to have_flash(:error, 'Some error occurred')
      end
    end

    context 'when any other error raised' do
      before do
        allow(Cdr::DownloadCallRecord).to receive(:call).and_raise(StandardError, 'Some error occurred')
      end

      it 'shows an error message' do
        subject

        click_on 'Call record'
        expect(show_page.flashes).to have_flash(:error, 'An unexpected error occurred: Some error occurred')
      end
    end
  end
end
