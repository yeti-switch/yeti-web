# frozen_string_literal: true

module Jobs
  class ReportScheduler < ::BaseJob
    self.cron_line = '*/15 * * * *'

    def execute
      customer_traffic_tasks.each do |task|
        next skip_task(task, "customer ##{task.customer_id} is missing or no longer a customer") if task.customer.nil?

        process_task(task) do |time_data|
          CreateReport::CustomerTraffic.call(
            date_start: time_data.date_from,
            date_end: time_data.date_to,
            customer: task.customer,
            send_to: existing_send_to(task)
          )
        end
      end

      custom_cdr_tasks.each do |task|
        next skip_task(task, "customer ##{task.customer_id} is missing") if task.customer_id && task.customer.nil?
        # TODO: remove together with filters_old column
        next skip_task(task, 'filters are outdated, scheduler must be recreated') if task.outdated_filters?

        process_task(task) do |time_data|
          CreateReport::CustomCdr.call(
            date_start: time_data.date_from,
            date_end: time_data.date_to,
            customer: task.customer,
            filters: task.filters,
            group_by: task.group_by,
            send_to: existing_send_to(task)
          )
        end
      end

      interval_cdr_tasks.each do |task|
        # TODO: remove together with filters_old column
        next skip_task(task, 'filters are outdated, scheduler must be recreated') if task.outdated_filters?

        process_task(task) do |time_data|
          CreateReport::IntervalCdr.call(
            date_start: time_data.date_from,
            date_end: time_data.date_to,
            filters: task.filters,
            group_by: task.group_by,
            aggregation_function: task.aggregation_function,
            aggregate_by: task.aggregate_by,
            interval_length: task.interval_length,
            send_to: existing_send_to(task)
          )
        end
      end

      vendor_traffic_tasks.each do |task|
        next skip_task(task, "vendor ##{task.vendor_id} is missing or no longer a vendor") if task.vendor.nil?

        process_task(task) do |time_data|
          CreateReport::VendorTraffic.call(
            date_start: time_data.date_from,
            date_end: time_data.date_to,
            vendor: task.vendor,
            send_to: existing_send_to(task)
          )
        end
      end
    end

    def process_task(task)
      capture_job_extra(id: task.id, class: task.class.name) do
        Cdr::Base.transaction do
          time_data = task.reschedule(time_now)
          yield(time_data)
          task.update_columns(last_run_at: time_now, next_run_at: time_data.next_run_at)
        end
      end
    end

    def existing_send_to(task)
      return task.send_to if task.send_to.blank?

      existing_ids = Billing::Contact.where(id: task.send_to).pluck(:id)
      missing_ids = task.send_to - existing_ids
      logger.warn { "#{self.class}: #{task.class.name} ##{task.id}: ignoring missing contacts #{missing_ids.join(', ')}" } if missing_ids.any?
      task.send_to - missing_ids
    end

    def skip_task(task, reason)
      logger.warn { "#{self.class}: skipping #{task.class.name} ##{task.id}: #{reason}" }
      task.update_columns(next_run_at: task.reschedule(time_now).next_run_at)
    end

    def customer_traffic_tasks
      Report::CustomerTrafficScheduler.where('next_run_at<?', time_now).preload(:customer)
    end

    def vendor_traffic_tasks
      Report::VendorTrafficScheduler.where('next_run_at<?', time_now).preload(:vendor)
    end

    def custom_cdr_tasks
      Report::CustomCdrScheduler.where('next_run_at<?', time_now).preload(:customer)
    end

    def interval_cdr_tasks
      Report::IntervalCdrScheduler.where('next_run_at<?', time_now).preload(:aggregation_function)
    end

    def time_now
      @time_now ||= Time.now
    end
  end
end
