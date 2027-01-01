# frozen_string_literal: true

class ContactsSingleOwner < ActiveRecord::Migration[7.2]
  def up
    execute %q{
      UPDATE notifications.contacts SET admin_user_id = NULL
        WHERE contractor_id IS NOT NULL AND admin_user_id IS NOT NULL;

      UPDATE notifications.contacts SET admin_user_id = NULL
        WHERE
          admin_user_id IS NOT NULL
          AND id NOT IN (
            SELECT MIN(id) FROM notifications.contacts WHERE admin_user_id IS NOT NULL GROUP BY admin_user_id
          );

      CREATE UNIQUE INDEX contacts_admin_user_id_key ON notifications.contacts USING btree (admin_user_id)
        WHERE admin_user_id IS NOT NULL;

      ALTER TABLE notifications.contacts ADD CONSTRAINT contacts_contractor_or_admin_user_check
        CHECK (contractor_id IS NULL OR admin_user_id IS NULL);
    }
  end

  def down
    execute %q{
      ALTER TABLE notifications.contacts DROP CONSTRAINT contacts_contractor_or_admin_user_check;
      DROP INDEX notifications.contacts_admin_user_id_key;
    }
  end
end
