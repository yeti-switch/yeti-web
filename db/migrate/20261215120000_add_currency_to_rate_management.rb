# frozen_string_literal: true

class AddCurrencyToRateManagement < ActiveRecord::Migration[7.2]
  def up
    execute <<~SQL
      ALTER TABLE ratemanagement.projects
        ADD COLUMN currency_id smallint NOT NULL DEFAULT 0
          CONSTRAINT projects_currency_id_fkey REFERENCES billing.currencies(id);
      CREATE INDEX "index_ratemanagement.projects_on_currency_id" ON ratemanagement.projects USING btree (currency_id);

      ALTER TABLE ratemanagement.pricelist_items
        ADD COLUMN currency_id smallint NOT NULL DEFAULT 0
          CONSTRAINT pricelist_items_currency_id_fkey REFERENCES billing.currencies(id);

      UPDATE ratemanagement.pricelist_items
        SET currency_id = dialpeers.currency_id
        FROM class4.dialpeers
        WHERE
          pricelist_items.to_delete
          AND dialpeers.id = pricelist_items.detected_dialpeer_ids[1]
          AND dialpeers.currency_id <> pricelist_items.currency_id;
    SQL
  end

  def down
    execute <<~SQL
      ALTER TABLE ratemanagement.pricelist_items DROP COLUMN currency_id;
      ALTER TABLE ratemanagement.projects DROP COLUMN currency_id;
    SQL
  end
end
