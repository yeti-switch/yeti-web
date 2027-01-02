# frozen_string_literal: true

# == Schema Information
#
# Table name: reports.cdr_interval_report_schedulers
# Database name: cdr
#
#  id              :integer(4)       not null, primary key
#  aggregate_by    :string
#  filters         :jsonb            not null
#  filters_old     :string
#  group_by        :string           is an Array
#  interval_length :integer(4)
#  last_run_at     :timestamptz
#  next_run_at     :timestamptz
#  send_to         :integer(4)       is an Array
#  created_at      :timestamptz
#  aggregator_id   :integer(4)
#  period_id       :integer(4)       not null
#
# Foreign Keys
#
#  cdr_interval_report_schedulers_period_id_fkey  (period_id => scheduler_periods.id)
#

FactoryBot.define do
  factory :interval_cdr_scheduler, class: 'Report::IntervalCdrScheduler' do
    period { Report::SchedulerPeriod.take || build(:period_scheduler) }
    group_by { %w[customer_acc_id] }
    interval_length { 5 }
    aggregation_function { Report::IntervalAggregator.take }
    aggregate_by { 'duration' }
  end
end
