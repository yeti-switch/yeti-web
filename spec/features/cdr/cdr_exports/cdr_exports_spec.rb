# frozen_string_literal: true

RSpec.describe 'CDR exports', type: :feature do
  include_context :login_as_admin

  describe 'index' do
    subject do
      visit cdr_exports_path(q: { time_zone_name_eq: 'Europe/Kyiv' })
    end

    let(:index_page) { ActiveAdminPages::CdrExportsIndexPage.new }
    let!(:account1) { create(:account, :with_customer) }
    let!(:account2) { create(:account, :with_customer) }
    let!(:cdr_exports) do
      [
        create(:cdr_export, time_zone_name: 'Europe/Kyiv'),
        create(:cdr_export, :completed, time_zone_name: 'Europe/Kyiv'),
        create(:cdr_export, :failed, time_zone_name: 'Europe/Kyiv'),
        create(:cdr_export, :deleted, time_zone_name: 'Europe/Kyiv'),
        create(:cdr_export, customer_account: account1, time_zone_name: 'Europe/Kyiv'),
        create(:cdr_export, :completed, customer_account: account1, time_zone_name: 'Europe/Kyiv'),
        create(:cdr_export, :deleted, customer_account: account2, time_zone_name: 'Europe/Kyiv')
      ]
    end

    it 'cdr export should be displayed' do
      subject
      expect(index_page.table).to have_rows(count: cdr_exports.size)

      cdr_exports.each do |cdr_export|
        row = index_page.table.row(cdr_export.id)
        expect(row).to have_cell(:id, exact_text: cdr_export.id.to_s)
        expect(row).to have_cell(:download)
        expect(row).to have_cell(:status, exact_text: cdr_export.status)
        expect(row).to have_cell(:fields, exact_text: cdr_export.fields.join(', '))
        expect(row).to have_cell(:filters, exact_text: cdr_export.filters.as_json.to_s)
        expect(row).to have_cell(:callback_url, exact_text: cdr_export.callback_url.to_s)
        expect(row).to have_cell(:created_at, exact_text: cdr_export.created_at.strftime('%F %T'))
        expect(row).to have_cell(:updated_at, exact_text: cdr_export.updated_at.strftime('%F %T'))
        expect(row).to have_cell(:uuid, exact_text: cdr_export.reload.uuid)
      end
    end
  end

  describe 'download', :js do
    subject do
      visit cdr_export_path(cdr_export)
      click_on 'Download'
    end

    let(:show_page) { ActiveAdminPages::CdrExportsShowPage.new }
    let(:cdr_export) { FactoryBot.create(:cdr_export, :completed, customer_account: account1, time_zone_name: 'Europe/Kyiv') }
    let!(:account1) { create(:account, :with_customer) }

    it 'should setup X-Accel-Redirect header' do
      expect(Cdr::DownloadCdrExport).to receive(:call).with(cdr_export:, response_object: be_present).and_call_original

      subject

      expect(response_headers['X-Accel-Redirect']).to eq("/x-redirect/cdr_export/#{cdr_export.filename}")
    end

    context 'when s3 storage is configured' do
      before do
        allow(YetiConfig).to receive(:s3_storage).and_return(
          OpenStruct.new(
            endpoint: 'http::some_example_s3_storage_url',
            cdr_export: OpenStruct.new(bucket: 'test-bucket')
          )
        )

        allow(S3AttachmentWrapper).to receive(:stream_to!).and_yield('dummy data')
      end

      it 'should download cdr_export file from S3' do
        expect(Cdr::DownloadCdrExport).to receive(:call).with(cdr_export:, response_object: be_present).and_call_original

        subject

        expect(response_headers['Content-Disposition']).to eq("attachment; filename=\"#{cdr_export.filename}\"")
        expect(page.current_path).to eq(cdr_export_path(cdr_export))
      end
    end

    context 'when Cdr::DownloadCdrExport::NotFoundError raised' do
      before do
        allow(Cdr::DownloadCdrExport).to receive(:call).and_raise(Cdr::DownloadCdrExport::NotFoundError, 'Cdr Export file not found')
      end

      it 'shows an error message' do
        subject

        expect(show_page.flashes).to have_flash(:error, 'Cdr Export file not found')
      end
    end

    context 'when Cdr::DownloadCdrExport::Error raised' do
      before do
        allow(Cdr::DownloadCdrExport).to receive(:call).and_raise(Cdr::DownloadCdrExport::Error, 'some error')
      end

      it 'shows an error message' do
        subject

        expect(show_page.flashes).to have_flash(:error, 'An unexpected error occurred: some error')
      end
    end

    context 'when any other error raised' do
      before do
        allow(Cdr::DownloadCdrExport).to receive(:call).and_raise(StandardError, 'some error')
      end

      it 'shows an error message' do
        subject

        expect(show_page.flashes).to have_flash(:error, 'An unexpected error occurred: some error')
      end
    end
  end
end
