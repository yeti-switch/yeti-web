# frozen_string_literal: true

class DropGuiconfigImportHelpersDir < ActiveRecord::Migration[7.2]
  def up
    execute %q{
      ALTER TABLE sys.guiconfig
        DROP COLUMN import_helpers_dir,
        DROP COLUMN cdr_unload_dir,
        DROP COLUMN cdr_unload_uri,
        DROP COLUMN max_records;
    }
  end

  def down
    execute %q{
      ALTER TABLE sys.guiconfig
        ADD COLUMN cdr_unload_dir character varying,
        ADD COLUMN cdr_unload_uri character varying,
        ADD COLUMN max_records integer DEFAULT 100500 NOT NULL,
        ADD COLUMN import_helpers_dir character varying DEFAULT '/tmp'::character varying;
    }
  end
end
