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
#  filter      :string
#  group_by    :string           is an Array
#  send_to     :integer(4)       is an Array
#  created_at  :timestamptz
#  customer_id :integer(4)
#
RSpec.describe Report::CustomCdr do
  describe '#destroy' do
    subject { report.destroy }

    let!(:report) { FactoryBot.create(:custom_cdr, completed: completed) }
    let!(:report_data) { FactoryBot.create(:custom_data, report: report) }
    let(:completed) { true }

    shared_examples :removes_report do
      it 'removes report with its data' do
        expect(subject).to be_truthy
        expect(Report::CustomCdr).not_to be_exists(report.id)
        expect(Report::CustomData).not_to be_exists(report_data.id)
      end
    end

    it_behaves_like :removes_report

    context 'when report is not completed' do
      let(:completed) { false }

      it_behaves_like :removes_report
    end

    context 'when report is being generated' do
      let(:completed) { false }

      before do
        locked = Report::CustomCdr.lock('FOR UPDATE NOWAIT')
        allow(Report::CustomCdr).to receive(:lock).with('FOR UPDATE NOWAIT').and_return(locked)
        allow(locked).to receive(:find_by).and_raise(ActiveRecord::LockWaitTimeout)
      end

      it 'refuses to remove report' do
        expect(subject).to be_falsey
        expect(report.errors.full_messages).to contain_exactly('Report is being generated and cannot be deleted')
        expect(Report::CustomCdr).to be_exists(report.id)
        expect(Report::CustomData).to be_exists(report_data.id)
      end
    end
  end
end
