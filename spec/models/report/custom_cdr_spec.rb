# frozen_string_literal: true

# == Schema Information
#
# Table name: reports.cdr_custom_report
# Database name: cdr
#
#  id          :integer(4)       not null, primary key
#  completed   :boolean          default(FALSE), not null
#  date_end    :timestamptz
#  date_start  :timestamptz
#  filters     :jsonb            not null
#  filters_old :string
#  group_by    :string           is an Array
#  send_to     :integer(4)       is an Array
#  created_at  :timestamptz
#  customer_id :integer(4)
#
RSpec.describe Report::CustomCdr do
  describe '#destroy' do
    subject { report.destroy! }

    let!(:report) { FactoryBot.create(:custom_cdr) }
    let!(:report_data) { FactoryBot.create(:custom_data, report: report) }

    it 'removes report with its data' do
      subject
      expect(Report::CustomCdr).not_to be_exists(report.id)
      expect(Report::CustomData).not_to be_exists(report_data.id)
    end
  end
end
