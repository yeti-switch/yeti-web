# frozen_string_literal: true

class CdrExportsTimeZoneNameNotNull < ActiveRecord::Migration[7.2]
  def up
    updated = exec_update(
      "UPDATE sys.cdr_exports SET time_zone_name = 'UTC' WHERE time_zone_name IS NULL OR time_zone_name = ''"
    )
    say "#{updated} CDR exports got time_zone_name UTC"
    change_column_null 'sys.cdr_exports', :time_zone_name, false
  end

  def down
    change_column_null 'sys.cdr_exports', :time_zone_name, true
  end
end
