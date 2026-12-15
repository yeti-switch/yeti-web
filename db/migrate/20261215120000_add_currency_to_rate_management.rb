# frozen_string_literal: true

class AddCurrencyToRateManagement < ActiveRecord::Migration[7.2]
  def up
    execute <<~SQL
      ALTER TABLE ratemanagement.projects
        ADD COLUMN currency_id smallint NOT NULL DEFAULT 0
          CONSTRAINT projects_currency_id_fkey REFERENCES billing.currencies(id);
      CREATE INDEX "index_ratemanagement.projects_on_currency_id" ON ratemanagement.projects USING btree (currency_id);

      ALTER TABLE ratemanagement.pricelist_items ADD COLUMN currency_id smallint NOT NULL DEFAULT 0;
    SQL
  end

  def down
    execute <<~SQL
      ALTER TABLE ratemanagement.pricelist_items DROP COLUMN currency_id;
      ALTER TABLE ratemanagement.projects DROP COLUMN currency_id;
    SQL
  end
end
