# frozen_string_literal: true

# == Schema Information
#
# Table name: reports.cdr_interval_report_aggregator
# Database name: cdr
#
#  id   :integer(4)       not null, primary key
#  name :string           not null
#
# Unique Constraints
#
#  cdr_interval_report_aggregator_name_key  (name)
#

class Report::IntervalAggregator < Cdr::Base
  self.table_name = 'reports.cdr_interval_report_aggregator'
end
