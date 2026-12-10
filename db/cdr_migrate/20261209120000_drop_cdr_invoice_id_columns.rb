# frozen_string_literal: true

class DropCdrInvoiceIdColumns < ActiveRecord::Migration[7.2]
  TABLES = %w[reports.cdr_custom_report_data reports.cdr_interval_report_data cdr.cdr].freeze

  def up
    execute "SET LOCAL lock_timeout = '10s'"
    TABLES.each do |table|
      execute <<-SQL
        ALTER TABLE #{table}
          DROP COLUMN IF EXISTS vendor_invoice_id,
          DROP COLUMN IF EXISTS customer_invoice_id;
      SQL
    end
  end

  def down
    execute "SET LOCAL lock_timeout = '10s'"
    TABLES.each do |table|
      execute <<-SQL
        ALTER TABLE #{table}
          ADD COLUMN IF NOT EXISTS vendor_invoice_id integer,
          ADD COLUMN IF NOT EXISTS customer_invoice_id integer;
      SQL
    end
  end
end
