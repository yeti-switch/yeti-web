# frozen_string_literal: true

class DropUnusedFunctions < ActiveRecord::Migration[7.2]
  def up
    execute <<~'SQL'
      DROP FUNCTION sys.cdr_createtable(integer);
      DROP FUNCTION sys.cdr_drop_table(character varying);
      DROP FUNCTION sys.cdr_reindex(character varying);
      DROP FUNCTION sys.cdrtable_tgr_reload();
      DROP FUNCTION class4.cdrs_i_tgf();
      DROP FUNCTION sys.cdr_export_data(character varying);
      DROP FUNCTION sys.cdr_export_data(character varying, character varying);
      DROP FUNCTION sys.version_check(integer);
      DROP FUNCTION sys.version_up(integer, character varying);
      DROP FUNCTION sys.checkcode();
      DROP FUNCTION sys.codecheck();
      DROP FUNCTION sys.hex_to_int(text);
      DROP FUNCTION sys.checkstat();
      DROP FUNCTION billing.bill_account(integer, numeric);
      DROP FUNCTION public.rewrite_dst(character varying);
      DROP FUNCTION public.rtest();
      DROP FUNCTION data_import.accounts_handler(character varying[]);
      DROP FUNCTION data_import.contractors_handler(character varying[]);
      DROP FUNCTION data_import.customers_auth_handler(character varying[]);
      DROP FUNCTION data_import.destinations_handler(character varying[]);
      DROP FUNCTION data_import.dialpeers_handler(character varying[]);
      DROP FUNCTION data_import.disconnect_policies_handler(character varying[]);
      DROP FUNCTION data_import.gateway_groups_handler(character varying[]);
      DROP FUNCTION data_import.gateways_handler(character varying[]);
      DROP FUNCTION data_import.rateplans_handler(character varying[]);
      DROP FUNCTION data_import.registrations_handler(character varying[]);
      DROP FUNCTION data_import.routing_groups_handler(character varying[]);
    SQL
  end

  def down
    execute <<~'SQL'
      CREATE OR REPLACE FUNCTION sys.cdr_createtable(i_offset integer) RETURNS void
          LANGUAGE plpgsql COST 10000
          AS $$
      DECLARE
      v_tbname varchar;
      v_ftbname varchar;
      v_tdate varchar;
      v_start varchar;
      v_end varchar;
      v_c integer;
      v_sql varchar;

      BEGIN
              -- get tablename for next month;
              v_tdate:=to_char(now()+'1 month'::interval - i_offset * '1 month'::interval ,'YYYYMM');
              v_start:=to_char(now()+'1 month'::interval - i_offset * '1 month'::interval ,'YYYY-MM-01');
              v_end:=to_char(now()+'2 month'::interval - i_offset * '1 month'::interval,'YYYY-MM-01');

              v_tbname:='cdrs_'||v_tdate;
              v_ftbname:='class4.'||v_tbname::varchar;
              
              -- CHECK if table exists
              SELECT into v_c count(*) from pg_tables where schemaname='class4' and tablename=v_tbname;
              IF v_c>0 THEN
                      RAISE NOTICE 'sys.cdr_createtable: next table % already created',v_tbname;
                      RETURN;
              ELSE
                      v_sql:='CREATE TABLE '||v_ftbname||'(
                      CONSTRAINT '||v_tbname||'_time_start_check CHECK (
                              time_start >= '''||v_start||'''::date
                              AND time_start < '''||v_end||'''::date
                      )
                      ) INHERITS (class4.cdrs)';
                      EXECUTE v_sql;
                      v_sql:='ALTER TABLE '||v_ftbname||' ADD PRIMARY KEY(id)';
                      EXECUTE v_sql;
                      RAISE NOTICE 'sys.cdr_createtable: next table % creating started',v_tbname;
                      PERFORM sys.cdr_reindex(v_tbname);
                      -- update trigger
                      INSERT INTO sys.cdr_tables(date_start,date_stop,"name",writable,readable) VALUES (v_start,v_end,v_ftbname,'t','t');
                      PERFORM sys.cdrtable_tgr_reload();
              END IF;
      END;
      $$;

      CREATE OR REPLACE FUNCTION sys.cdr_drop_table(i_tbname character varying) RETURNS void
          LANGUAGE plpgsql
          AS $$
      DECLARE
      v_t record;
      BEGIN
          SELECT INTO v_t * from sys.cdr_tables WHERE "name"=i_tbname;
          IF FOUND THEN
              if v_t.writable THEN
                  RAISE EXCEPTION 'sys.cdr_drop_table: table used, cant drop.';
              ELSE
                  EXECUTE 'DROP TABLE '||v_t.name;
                  DELETE FROM sys.cdr_tables where id=v_t.id;
                  PERFORM cdrtable_tgr_reload();
              END IF;
          END IF;
      END;
      $$;

      CREATE OR REPLACE FUNCTION sys.cdr_reindex(i_tbname character varying) RETURNS void
          LANGUAGE plpgsql
          AS $$
      DECLARE
      v_c integer;
      v_sql varchar;
      v_indname varchar;
      v_chname varchar:='class4';
      BEGIN
              SELECT into v_c count(*) from pg_tables where schemaname='class4' and tablename=i_tbname;
              IF v_c=0 THEN
                      RAISE EXCEPTION 'sys.cdr_reindex: table % not exist',i_tbname;
              ELSE
                      -- CHECK primary key
                      SELECT into v_indname conname from pg_catalog.pg_constraint  where conname like i_tbname||'_pkey%';
                      IF NOT FOUND THEN
                              v_sql:='ALTER TABLE '||i_tbname||' ADD PRIMARY KEY (id);';
                              EXECUTE v_sql;
                              RAISE NOTICE 'sys.cdr_reindex: % add primary key' ,i_tbname;
                      END IF;
      /*
                      -- UNIQUE index on out_call_id;
                      SELECT into v_indname indexname FROM pg_catalog.pg_indexes WHERE schemaname=v_chname AND tablename=i_tbname AND indexdef LIKE '%(out_call_id)%';
                      IF NOT FOUND THEN
                              v_sql:='CREATE UNIQUE INDEX ON '||v_chname||'.'||i_tbname||' USING btree (out_call_id);';
                              RAISE NOTICE 'sys.cdr_reindex: % add index out_call_id' ,i_tbname;
                              EXECUTE v_sql;
                      ELSE
                              v_sql:='CREATE UNIQUE INDEX ON '||v_chname||'.'||i_tbname||' USING btree (out_call_id);';
                              EXECUTE v_sql;
                              v_sql:='DROP INDEX cdrs.'||v_indname;
                              EXECUTE v_sql;
                              RAISE NOTICE 'sys.cdr_reindex: % reindex out_call_id' ,i_tbname;
                      END IF;
      */
                      -- index on time_inviteprocessed;
                      SELECT into v_indname indexname FROM pg_catalog.pg_indexes WHERE schemaname=v_chname AND tablename=i_tbname AND indexdef LIKE '%(time_start)%';
                      IF NOT FOUND THEN
                              v_sql:='CREATE INDEX ON '||v_chname||'.'||i_tbname||' USING btree (time_start);';
                              EXECUTE v_sql;
                              RAISE NOTICE 'sys.cdr_reindex: % add index time_start' ,i_tbname;
                      ELSE
                              v_sql:='CREATE INDEX ON '||v_chname||'.'||i_tbname||' USING btree (time_start);';
                              EXECUTE v_sql;
                              v_sql:='DROP INDEX cdrs.'||v_indname;
                              EXECUTE v_sql;
                              RAISE NOTICE 'sys.cdr_reindex: % reindex time_invite' ,i_tbname;
                      END IF;

              END IF;
              RETURN ;
      END;
      $$;

      CREATE OR REPLACE FUNCTION sys.cdrtable_tgr_reload() RETURNS void
          LANGUAGE plpgsql
          AS $_$
      DECLARE
      v_tbname varchar;
      v_sql1 varchar:='CREATE OR REPLACE FUNCTION class4.cdrs_i_tgf() RETURNS trigger AS $trg$ 
      BEGIN  [MEAT]  
      RETURN NULL; 
      END; $trg$ LANGUAGE plpgsql VOLATILE COST 100';
      --v_sql2 varchar:='ALTER FUNCTION cdrs.cdrs_i_tgf() OWNER TO accadmin;';
      v_tb_row record;
      v_meat varchar;
      v_prfx varchar;
      v_counter integer;
      BEGIN
              v_meat:='';
              v_counter:='1';
              PERFORM * FROM sys.cdr_tables WHERE writable='t';
              IF NOT FOUND THEN
                  RAISE EXCEPTION 'no tables for write data';
              end IF;
              FOR v_tb_row IN SELECT * FROM sys.cdr_tables WHERE writable='t' ORDER BY date_start LOOP
                      IF v_counter=1 THEN
                              v_prfx='IF ';
                      ELSE 
                              v_prfx='ELSIF ';
                      END IF;
                      v_meat:=v_meat||v_prfx||'( NEW.time_start >= DATE '''||v_tb_row.date_start||''' AND NEW.time_start < DATE '''||v_tb_row.date_stop||''' ) THEN INSERT INTO '||v_tb_row.name||' VALUES (NEW.*);'|| E'\n';
                      v_counter:=v_counter+1;
              END LOOP;
              v_meat:=v_meat||' ELSE '|| E'\n'||' RAISE EXCEPTION ''class4.cdrs_i_tg: time_start out of range.''; '||E'\n'||' END IF;';
              v_sql1:=REPLACE(v_sql1,'[MEAT]',v_meat);
              set standard_conforming_strings=on;
              EXECUTE v_sql1;
            --  EXECUTE v_sql2;
              RAISE NOTICE 'sys.cdrtable_tgr_reload: CDR trigger reloaded';
             -- RETURN 'OK';
      END;
      $_$;

      CREATE OR REPLACE FUNCTION class4.cdrs_i_tgf() RETURNS trigger
          LANGUAGE plpgsql
          AS $$ 
      BEGIN  IF ( NEW.time_start >= DATE '2013-01-01' AND NEW.time_start < DATE '2013-02-01' ) THEN INSERT INTO class4.cdrs_201301 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2013-02-01' AND NEW.time_start < DATE '2013-03-01' ) THEN INSERT INTO class4.cdrs_201302 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2013-03-01' AND NEW.time_start < DATE '2013-04-01' ) THEN INSERT INTO class4.cdrs_201303 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2013-06-01' AND NEW.time_start < DATE '2013-07-01' ) THEN INSERT INTO class4.cdrs_201306 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2013-07-01' AND NEW.time_start < DATE '2013-08-01' ) THEN INSERT INTO class4.cdrs_201307 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2013-08-01' AND NEW.time_start < DATE '2013-09-01' ) THEN INSERT INTO class4.cdrs_201308 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2013-09-01' AND NEW.time_start < DATE '2013-10-01' ) THEN INSERT INTO class4.cdrs_201309 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2013-10-01' AND NEW.time_start < DATE '2013-11-01' ) THEN INSERT INTO class4.cdrs_201310 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2013-11-01' AND NEW.time_start < DATE '2013-12-01' ) THEN INSERT INTO class4.cdrs_201311 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2013-12-01' AND NEW.time_start < DATE '2014-01-01' ) THEN INSERT INTO class4.cdrs_201312 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2014-01-01' AND NEW.time_start < DATE '2014-02-01' ) THEN INSERT INTO class4.cdrs_201401 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2014-02-01' AND NEW.time_start < DATE '2014-03-01' ) THEN INSERT INTO class4.cdrs_201402 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2014-03-01' AND NEW.time_start < DATE '2014-04-01' ) THEN INSERT INTO class4.cdrs_201403 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2014-04-01' AND NEW.time_start < DATE '2014-05-01' ) THEN INSERT INTO class4.cdrs_201404 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2014-05-01' AND NEW.time_start < DATE '2014-06-01' ) THEN INSERT INTO class4.cdrs_201405 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2014-06-01' AND NEW.time_start < DATE '2014-07-01' ) THEN INSERT INTO class4.cdrs_201406 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2014-07-01' AND NEW.time_start < DATE '2014-08-01' ) THEN INSERT INTO class4.cdrs_201407 VALUES (NEW.*);
      ELSIF ( NEW.time_start >= DATE '2014-08-01' AND NEW.time_start < DATE '2014-09-01' ) THEN INSERT INTO class4.cdrs_201408 VALUES (NEW.*);
       ELSE 
       RAISE EXCEPTION 'class4.cdrs_i_tg: time_start out of range.'; 
       END IF;  
      RETURN NULL; 
      END; $$;

      CREATE OR REPLACE FUNCTION sys.cdr_export_data(i_tbname character varying) RETURNS void
          LANGUAGE plpgsql
          AS $$
      DECLARE
          v_file varchar:='/var/spool/yeti-rs/';
      BEGIN
          v_file:=v_file||i_tbname||'-'||now()::varchar;
          execute 'COPY '||i_tbname||' TO '''||v_file||''' WITH CSV HEADER QUOTE AS ''"'' FORCE QUOTE *';
      END;
      $$;

      CREATE OR REPLACE FUNCTION sys.cdr_export_data(i_tbname character varying, i_dir character varying) RETURNS void
          LANGUAGE plpgsql
          AS $$
      DECLARE
          v_file varchar;
      BEGIN
          v_file:=i_dir||'/'||i_tbname||'-'||now()::varchar;
          execute 'COPY '||i_tbname||' TO '''||v_file||''' WITH CSV HEADER QUOTE AS ''"'' FORCE QUOTE *';
      END;
      $$;

      CREATE OR REPLACE FUNCTION sys.version_check(i_ver integer) RETURNS void
          LANGUAGE plpgsql COST 10
          AS $$
      DECLARE
      v_num integer;
      BEGIN 
          select into v_num "number" from sys.version ORDER BY "number" desc limit 1;
          if v_num=i_ver THEN
              RETURN;
          END IF;
          RAISE EXCEPTION 'Invalid version';
      END;
      $$;

      CREATE OR REPLACE FUNCTION sys.version_up(i_ver integer, i_comment character varying) RETURNS void
          LANGUAGE plpgsql COST 10
          AS $$
      DECLARE
      v_num integer;
      BEGIN 
          select into v_num "number" from sys.version ORDER BY "number" desc limit 1;
          if NOT FOUND THEN
              RAISE WARNING 'first verstion';
          ELSE
              if v_num>i_ver THEN
                  RAISE EXCEPTION 'database version too high';
              end if;
          END IF;
          INSERT INTO sys.version("number","comment") values(i_ver,i_comment);
      END;
      $$;

      CREATE OR REPLACE FUNCTION sys.checkcode() RETURNS TABLE(o_schema character varying, o_name character varying, o_hash character varying)
          LANGUAGE plpgsql COST 10
          AS $$
      DECLARE
      BEGIN 
      RETURN QUERY
      SELECT pn.nspname::varchar,
      pp.proname::varchar,
      md5(pp.prosrc)::varchar
      from pg_proc pp 
      join pg_namespace pn on pp.pronamespace=pn.oid
      join pg_roles pa ON pa.oid=proowner
      WHERE pn.nspname !~ '^pg_' AND 
      pn.nspname <> 'information_schema' AND
      pa.rolname=current_user
      ORDER BY pn.nspname,pp.proname,pp.proargtypes;
      END;
      $$;

      CREATE OR REPLACE FUNCTION sys.codecheck() RETURNS TABLE(o_schema character varying, o_name character varying, o_hash character varying)
          LANGUAGE plpgsql COST 10
          AS $$
      DECLARE
      BEGIN 
      RETURN QUERY
      SELECT pn.nspname::varchar,
      pp.proname::varchar,
      md5(pp.prosrc)::varchar
      from pg_proc pp 
      join pg_namespace pn on pp.pronamespace=pn.oid
      join pg_roles pa ON pa.oid=proowner
      WHERE pn.nspname !~ '^pg_' AND 
      pn.nspname <> 'information_schema' AND
      pa.rolname=current_user
      ORDER BY pn.nspname,pp.proname;
      END;
      $$;

      CREATE OR REPLACE FUNCTION sys.hex_to_int(i_hex text, OUT o_dec integer) RETURNS integer
          LANGUAGE plpgsql IMMUTABLE STRICT
          AS $$ 
      BEGIN 
          EXECUTE 'SELECT x''' || i_hex || '''::integer' INTO o_dec; 
          RETURN; 
      END $$;

      CREATE OR REPLACE FUNCTION sys.checkstat() RETURNS void
          LANGUAGE plpgsql COST 10
          AS $$
      DECLARE
              v_lock record;
      BEGIN 
              /* DP  locking*/
              FOR v_lock IN SELECT  dp.id AS id,
                                      dp.asr_limit AS asr_limit,
                                      dp.acd_limit as acd_limit,
                                      dp.vendor_id as vendor_id,
                                      st.asr as asr,
                                      st.acd as acd
                              FROM class4.dialpeers dp LEFT JOIN runtime_stats.dialpeers_stats st
                              ON dp.id=st.dialpeer_id
                              WHERE   (dp.asr_limit>0 AND asr<asr_limit AND NOT dp.locked) OR
                                      (dp.acd_limit>0 AND acd<acd_limit AND NOT dp.locked) OR
                                      (dp.locked AND st.asr IS NULL)
              LOOP
                      IF NOT v_lock.locked THEN
                              -- locking
                              IF v_lock.asr<v_lock.asr_limit THEN
                                      --process asr
                                      --sys.dplock_event(v_lock,asr);
                              ELSE 
                                      --sys.dplock_event(v_lock,acd);
                                      --process acd
                              END IF;
                              UPDATE runtime_stats.dialpeers_stats set locked_at=now() where id=v_lock.id;
                              UPDATE class4.dialpeers set locked='t' where id=v_lock.id;
                       ELSE
                              --unlocking if good quality or stats not found
                              IF v_lock.asr>=v_lock.asr_limit OR v_lock.acd>=v_lock.acd_limit OR v_lock.asr IS NULL THEN
                                      UPDATE runtime_stats.dialpeers_stats set unlocked_at=now() where id=v_lock.id;
                                      UPDATE class4.dialpeers set locked='f' where id=v_lock.id;
                              END IF;
                       END IF;
              END LOOP;

              /* GW locking */
              FOR v_lock IN SELECT    gw.id AS id,
                                      gw.asr_limit AS asr_limit,
                                      gw.acd_limit as acd_limit,
                                      gw.contractor_id AS contractor_id,
                                      st.asr as asr,
                                      st.acd as acd
                              FROM class4.gateways gw JOIN runtime_stats.gateways_stats st
                              ON gw.id=st.gateway_id
                              WHERE acd<acd_limit OR acd<acd_limit and not gw.locked
              LOOP
                      IF v_lock.asr<v_lock.asr_limit THEN
                              --process asr
                      ELSE 
                              --process acd
                      END IF;
                      UPDATE runtime_stats.gateways_stats set locked_at=now() where id=v_lock.id;
                      UPDATE class4.gateways set locked='t' where id=v_lock.id;
              END LOOP;

              --FOR v_id in SELECT id from runtime_stats.dialpeers_stats WHERE locked)

      END;
      $$;

      CREATE OR REPLACE FUNCTION billing.bill_account(i_account_id integer, i_amount numeric) RETURNS boolean
          LANGUAGE plpgsql COST 10
          AS $$

      DECLARE
      i integer;
      v_id bigint;
      BEGIN
              UPDATE billing.accounts SET balance=balance-i_amount WHERE id=i_account_id;
              RETURN FOUND;
      END;
      $$;

      CREATE OR REPLACE FUNCTION public.rewrite_dst(i_dst character varying) RETURNS character varying
          LANGUAGE sql
          AS $_$
              SELECT CASE
                      WHEN $1 like 'sip:SKYPE%'
                              THEN regexp_replace($1,'^sip:SKYPE(.*)@(.*)',E'Skype: \\1','i')
                      WHEN $1 like 'sip:GTALK%'
                              THEN regexp_replace($1,'^sip:GTALK(.*)@(.*)',E'Gtalk: \\1','i')
                      WHEN $1 like 'sip:IAX%'
                              THEN 'IAX'::varchar
                      WHEN $1 like 'sip:H323%'
                              THEN 'H323'
                      WHEN $1 like 'tel:%'
                              THEN regexp_replace($1,'^tel:(.*)',E'PSTN: \\1','i')
                      WHEN $1 like '%@sip.didreseller.com'
                              THEN 'ACF'
                      ELSE    $1
                      END;
      $_$;

      CREATE OR REPLACE FUNCTION public.rtest() RETURNS SETOF integer
          LANGUAGE plpgsql
          AS $$
      declare
      i INTEGER;
      begin
      for i in select * from generate_series(1,10)
      loop
      return next i;
      end loop;
      return;
      end
      $$;

      CREATE OR REPLACE FUNCTION data_import.accounts_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN
          UPDATE data_import.import_accounts as ta 
              SET contractor_id=tb.id
          from public.contractors tb 
          WHERE ta.contractor_name=tb.name;
          
          PERFORM data_import.resolve_object_id('billing.accounts','data_import.import_accounts',i_uf);
      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.contractors_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN
          PERFORM data_import.resolve_object_id('public.contractors','data_import.import_contractors',i_uf);
      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.customers_auth_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN
      UPDATE data_import.import_customers_auth as ta 
          SET routing_group_id=tb.id
          from class4.routing_groups tb 
          WHERE ta.routing_group_name=tb.name;

      UPDATE data_import.import_customers_auth as ta 
          SET rateplan_id=tb.id
          from class4.rateplans tb 
          WHERE ta.rateplan_name=tb.name;

      UPDATE data_import.import_customers_auth as ta 
          SET gateway_id=tb.id
          from class4.gateways tb 
          WHERE ta.gateway_name=tb.name;
          
      UPDATE data_import.import_customers_auth as ta 
          SET account_id=tb.id,
              customer_id=tb.contractor_id
          from billing.accounts tb 
          WHERE ta.account_name=tb.name;

      UPDATE data_import.import_customers_auth as ta 
          SET dump_level_id=tb.id
          from class4.dump_level tb 
          WHERE ta.dump_level_name=tb.name;

      UPDATE data_import.import_customers_auth as ta 
          SET pop_id=tb.id
          from sys.pops tb 
          WHERE ta.pop_name=tb.name;

      UPDATE data_import.import_customers_auth as ta 
          SET diversion_policy_id=tb.id
          from class4.diversion_policy tb 
          WHERE ta.diversion_policy_name=tb.name;
          

      UPDATE data_import.import_customers_auth SET src_prefix='' WHERE src_prefix IS NULL;
      UPDATE data_import.import_customers_auth SET dst_prefix='' WHERE dst_prefix IS NULL;

      PERFORM data_import.resolve_object_id('customers_auth',i_uf);

      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.destinations_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN
      UPDATE data_import.import_destinations as ta 
          SET rateplan_id=tb.id
          from class4.rateplans tb 
          WHERE ta.rateplan_name=tb.name;

      UPDATE data_import.import_destinations as ta 
          SET rate_policy_id=tb.id
          from class4.destination_rate_policy tb 
          WHERE ta.rate_policy_name=tb.name;

      PERFORM data_import.resolve_object_id('destinations',i_uf);
      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.dialpeers_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN

      UPDATE data_import.import_dialpeers as ta 
          SET routing_group_id=tb.id
          from class4.routing_groups tb 
          WHERE ta.routing_group_name=tb.name;

      UPDATE data_import.import_dialpeers as ta 
          SET gateway_id=tb.id
          from class4.gateways tb 
          WHERE ta.gateway_name=tb.name;

      UPDATE data_import.import_dialpeers as ta 
          SET account_id=tb.id,
              vendor_id=tb.contractor_id
          from billing.accounts tb 
          WHERE ta.account_name=tb.name;

      UPDATE data_import.import_dialpeers SET asr_limit=0 WHERE asr_limit IS NULL;
      --UPDATE data_import.import_dialpeers SET acd_prefix='' WHERE dst_prefix IS NULL;

      PERFORM data_import.resolve_object_id('dialpeers',i_uf);

      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.disconnect_policies_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN
          PERFORM data_import.resolve_object_id('class4.disconnect_policy','data_import.import_disconnect_policies',i_uf);
      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.gateway_groups_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN
          UPDATE data_import.import_gateway_groups as ta 
              SET vendor_id=tb.id
          from public.contractors tb 
          WHERE ta.vendor_name=tb.name;
          
          PERFORM data_import.resolve_object_id('class4.gateway_groups','data_import.import_gateway_groups',i_uf);
      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.gateways_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE

      BEGIN

          UPDATE data_import.import_gateways as ta 
              SET contractor_id=tb.id
          from public.contractors tb 
          WHERE ta.contractor_name=tb.name;

          UPDATE data_import.import_gateways as ta 
              SET session_refresh_method_id=tb.id
          from class4.session_refresh_methods tb 
          WHERE ta.session_refresh_method_name=tb.name;

          UPDATE data_import.import_gateways as ta 
              SET pop_id=tb.id
          from sys.pops tb 
          WHERE ta.pop_name=tb.name;

          UPDATE data_import.import_gateways as ta 
              SET gateway_group_id=tb.id
          from class4.gateway_groups tb 
          WHERE ta.gateway_group_name=tb.name;


          PERFORM data_import.resolve_object_id('class4.gateways','data_import.import_gateways',i_uf);

      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.rateplans_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN
      PERFORM data_import.resolve_object_id('rateplans',i_uf);
      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.registrations_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN

      UPDATE data_import.import_registrations as ta 
          SET pop_id=tb.id
          from sys.pops tb 
          WHERE ta.pop_name=tb.name;

      UPDATE data_import.import_registrations as ta 
          SET node_id=tb.id
          from sys.nodes tb 
          WHERE ta.node_name=tb.name;

      PERFORM data_import.resolve_object_id('class4.registrations','data_import.import_registrations',i_uf);

      END;
      $$;

      CREATE OR REPLACE FUNCTION data_import.routing_groups_handler(i_uf character varying[]) RETURNS void
          LANGUAGE plpgsql COST 6000
          AS $$
      DECLARE
      BEGIN
          UPDATE data_import.import_routing_groups as ta 
          SET sorting_id=tb.id
          from class4.sortings tb
          WHERE ta.sorting_name=tb.name;

          PERFORM data_import.resolve_object_id('class4.routing_groups','data_import.import_routing_groups',i_uf);
      END;
      $$;
    SQL
  end
end
