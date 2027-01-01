# frozen_string_literal: true

class AddAccessTokenToOauthAccessGrants < ActiveRecord::Migration[7.2]
  def up
    execute %q{
      ALTER TABLE gui.oauth_access_grants ADD COLUMN access_token_id bigint;
      CREATE INDEX index_oauth_access_grants_on_access_token_id ON gui.oauth_access_grants USING btree (access_token_id);
    }
  end

  def down
    execute %q{
      ALTER TABLE gui.oauth_access_grants DROP COLUMN access_token_id;
    }
  end
end
