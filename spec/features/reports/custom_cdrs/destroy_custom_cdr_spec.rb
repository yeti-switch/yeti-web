# frozen_string_literal: true

RSpec.describe 'Destroy Reports Custom Cdrs', type: :feature do
  include_context :login_as_admin

  let(:csrf_token) { find('meta[name="csrf-token"]', visible: false)[:content] }
  let(:flashes) { PageObjects::GenericPage.new.flashes }

  describe 'single destroy' do
    subject do
      visit custom_cdrs_path
      page.driver.submit :delete, custom_cdr_path(report), authenticity_token: csrf_token
    end

    let!(:report) { FactoryBot.create(:custom_cdr, completed: false) }

    it 'schedules async destroy on the report queue' do
      expect { subject }.to have_enqueued_job(AsyncBatchDestroyJob)
        .on_queue('report')
        .with('Report::CustomCdr', Report::CustomCdr.where(id: [report.id]).to_sql, a_hash_including(whodunnit: admin_user.id))

      expect(flashes).to have_flash(:notice, 'Batch Delete is scheduled')
    end

    context 'when report is being generated' do
      before { allow(Report::CustomCdr).to receive(:not_generating_ids).and_return([]) }

      it 'does not schedule destroy' do
        expect { subject }.not_to have_enqueued_job(AsyncBatchDestroyJob)

        expect(flashes).to have_flash(:error, "Custom Cdr ##{report.id} is being generated and cannot be deleted")
      end
    end
  end

  describe 'batch destroy' do
    subject do
      visit custom_cdrs_path
      page.driver.submit :post, batch_action_custom_cdrs_path,
                         authenticity_token: csrf_token,
                         batch_action: 'destroy',
                         collection_selection: [report.id, generating_report.id]
    end

    let!(:report) { FactoryBot.create(:custom_cdr, :completed) }
    let!(:generating_report) { FactoryBot.create(:custom_cdr, completed: false) }

    before do
      allow(Report::CustomCdr).to receive(:not_generating_ids).and_wrap_original do |m, ids|
        m.call(ids - [generating_report.id])
      end
    end

    it 'schedules async destroy of reports that are not being generated' do
      expect { subject }.to have_enqueued_job(AsyncBatchDestroyJob)
        .on_queue('report')
        .with('Report::CustomCdr', Report::CustomCdr.where(id: [report.id]).to_sql, a_hash_including(whodunnit: admin_user.id))

      expect(flashes).to have_flash(:notice, 'Batch Delete is scheduled for 1 report(s), 1 report(s) being generated skipped')
    end

    context 'when admin has no remove permission' do
      before do
        policy_roles = Rails.configuration.policy_roles.deep_merge(user: { 'Report/CustomCdr': { remove: false } })
        allow(Rails.configuration).to receive(:policy_roles).and_return(policy_roles)
      end

      it 'does not schedule destroy' do
        expect { subject }.not_to have_enqueued_job(AsyncBatchDestroyJob)
      end
    end
  end
end
