# frozen_string_literal: true

# == Schema Information
#
# Table name: reports.cdr_interval_report
# Database name: cdr
#
#  id              :integer(4)       not null, primary key
#  aggregate_by    :string           not null
#  completed       :boolean          default(FALSE), not null
#  date_end        :timestamptz      not null
#  date_start      :timestamptz      not null
#  filters         :jsonb            not null
#  filters_old     :string
#  group_by        :string           default([]), not null, is an Array
#  interval_length :integer(4)       not null
#  send_to         :integer(4)       is an Array
#  created_at      :timestamptz      not null
#  aggregator_id   :integer(4)       not null
#
# Foreign Keys
#
#  cdr_interval_report_aggregator_id_fkey  (aggregator_id => cdr_interval_report_aggregator.id)
#

RSpec.describe Report::IntervalCdr do
  describe '#destroy' do
    subject { report.destroy! }

    let!(:report) { FactoryBot.create(:interval_cdr) }
    let!(:report_data) { FactoryBot.create(:interval_data, report: report) }

    it 'removes report with its data' do
      subject
      expect(Report::IntervalCdr).not_to be_exists(report.id)
      expect(Report::IntervalData).not_to be_exists(report_data.id)
    end
  end
end
