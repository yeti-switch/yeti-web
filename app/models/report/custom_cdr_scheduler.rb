# frozen_string_literal: true

# == Schema Information
#
# Table name: reports.cdr_custom_report_schedulers
# Database name: cdr
#
#  id          :integer(4)       not null, primary key
#  filters     :jsonb            not null
#  filters_old :string
#  group_by    :string           is an Array
#  last_run_at :timestamptz
#  next_run_at :timestamptz
#  send_to     :integer(4)       is an Array
#  created_at  :timestamptz
#  customer_id :integer(4)
#  period_id   :integer(4)       not null
#
# Foreign Keys
#
#  cdr_custom_report_schedulers_period_id_fkey  (period_id => scheduler_periods.id)
#

class Report::CustomCdrScheduler < Cdr::Base
  self.table_name = 'reports.cdr_custom_report_schedulers'
  belongs_to :period, class_name: 'Report::SchedulerPeriod', foreign_key: :period_id
  belongs_to :customer, class_name: 'Contractor', foreign_key: :customer_id, optional: true
  validates :group_by, :period, presence: true

  include Hints
  include WithCdrFilters

  def contacts
    @contacts ||= Billing::Contact.where(id: send_to)
  end

  before_create do
    self.next_run_at = reschedule(Time.now).next_run_at
  end

  def reschedule(time_now)
    period.time_data(time_now)
  end

  validate do
    if send_to.present? && send_to.any?
      errors.add(:send_to, :invalid) if contacts.count != send_to.count
    end
    if group_by.present? && group_by.any? { |field| Report::CustomCdr::CDR_COLUMNS.exclude?(field.to_sym) }
      errors.add(:group_by, :invalid)
    end
  end

  def send_to=(send_to_ids)
    self[:send_to] = send_to_ids.reject(&:blank?)
  end

  def group_by=(value)
    self[:group_by] = value.reject(&:blank?)
  end
end
