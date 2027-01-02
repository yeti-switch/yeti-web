# frozen_string_literal: true

class AddFiltersToCdrReports < ActiveRecord::Migration[7.2]
  def up
    execute %q{
      ALTER TABLE reports.cdr_custom_report RENAME COLUMN filter TO filters_old;
      ALTER TABLE reports.cdr_custom_report ADD COLUMN filters jsonb NOT NULL DEFAULT '{}'::jsonb;

      ALTER TABLE reports.cdr_custom_report_schedulers RENAME COLUMN filter TO filters_old;
      ALTER TABLE reports.cdr_custom_report_schedulers ADD COLUMN filters jsonb NOT NULL DEFAULT '{}'::jsonb;

      ALTER TABLE reports.cdr_interval_report RENAME COLUMN filter TO filters_old;
      ALTER TABLE reports.cdr_interval_report ADD COLUMN filters jsonb NOT NULL DEFAULT '{}'::jsonb;

      ALTER TABLE reports.cdr_interval_report_schedulers RENAME COLUMN filter TO filters_old;
      ALTER TABLE reports.cdr_interval_report_schedulers ADD COLUMN filters jsonb NOT NULL DEFAULT '{}'::jsonb;
    }
  end

  def down
    execute %q{
      ALTER TABLE reports.cdr_custom_report DROP COLUMN filters;
      ALTER TABLE reports.cdr_custom_report RENAME COLUMN filters_old TO filter;

      ALTER TABLE reports.cdr_custom_report_schedulers DROP COLUMN filters;
      ALTER TABLE reports.cdr_custom_report_schedulers RENAME COLUMN filters_old TO filter;

      ALTER TABLE reports.cdr_interval_report DROP COLUMN filters;
      ALTER TABLE reports.cdr_interval_report RENAME COLUMN filters_old TO filter;

      ALTER TABLE reports.cdr_interval_report_schedulers DROP COLUMN filters;
      ALTER TABLE reports.cdr_interval_report_schedulers RENAME COLUMN filters_old TO filter;
    }
  end
end
