# frozen_string_literal: true

module ResourceDSL
  module ActsAsAsyncReportDestroy
    def acts_as_async_report_destroy
      config.batch_actions = true

      controller do
        def destroy
          authorize! ActiveAdmin::Auth::DESTROY, resource
          if resource_class.not_generating_ids([resource.id]).any?
            schedule_report_destroy([resource.id])
            flash[:notice] = I18n.t('flash.actions.batch_actions.batch_destroy.job_scheduled')
          else
            flash[:error] = "#{active_admin_config.resource_label} ##{resource.id} is being generated and cannot be deleted"
          end
          redirect_to collection_path
        end

        private

        def schedule_report_destroy(ids)
          AsyncBatchDestroyJob.set(queue: 'report').perform_later(
            resource_class.name,
            resource_class.where(id: ids).to_sql,
            { whodunnit: current_admin_user.id, controller_info: info_for_paper_trail }
          )
        end
      end

      batch_action :destroy, confirm: 'Are you sure?', if: proc { authorized?(ActiveAdmin::Auth::DESTROY, resource_class) } do |selected_ids|
        authorize! ActiveAdmin::Auth::DESTROY, resource_class
        existing_ids = batch_action_collection.where(id: selected_ids).pluck(:id)
        ids = resource_class.not_generating_ids(existing_ids)
        skipped = existing_ids.size - ids.size
        schedule_report_destroy(ids) if ids.any?
        notice = "Batch Delete is scheduled for #{ids.size} report(s)"
        notice += ", #{skipped} report(s) being generated skipped" if skipped.positive?
        redirect_to collection_path, notice: notice
      end
    end
  end
end
