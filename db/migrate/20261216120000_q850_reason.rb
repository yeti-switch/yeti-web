# frozen_string_literal: true

class Q850Reason < ActiveRecord::Migration[7.2]
  def up
    execute %q{
      alter table sys.guiconfig add q850_mode_id smallint not null default 1;
      alter table class4.disconnect_policy add q850_mode_id smallint not null default 0;

      alter table class4.disconnect_code
        add q850_cause smallint,
        add q850_text varchar,
        add constraint disconnect_code_q850_cause_check check (q850_cause between 1 and 127);

      alter table class4.disconnect_policy_code
        add q850_cause smallint,
        add q850_text varchar,
        add constraint disconnect_policy_code_q850_cause_check check (q850_cause between 1 and 127);

      -- Q.850 causes for Yeti's own disconnect codes where the code says more than its SIP code.
      -- Other codes get the cause of the SIP code sent (RFC 3398).
      update class4.disconnect_code set q850_cause = v.cause
      from (values
        (111, 3), (113, 3),
        (125, 41), (132, 41), (129, 41),
        (126, 102), (127, 102), (128, 102),
        (131, 20),
        (133, 34), (1506, 34), (1507, 34), (1508, 34), (1509, 34), (1510, 34), (1511, 34), (1512, 34), (1601, 34),
        (134, 47),
        (142, 88), (143, 88),
        (1505, 19),
        (1513, 17),
        (1514, 42), (1515, 42), (8012, 42),
        (8013, 21), (8014, 21)
      ) as v(id, cause)
      where disconnect_code.id = v.id;

CREATE FUNCTION switch22.load_q850_modes() RETURNS TABLE(o_policy_id integer, o_q850_mode_id smallint)
    LANGUAGE plpgsql COST 10
    AS $$
BEGIN
  -- o_policy_id 0: global mode
  RETURN QUERY
    SELECT 0, g.q850_mode_id
    FROM sys.guiconfig g
    ORDER BY g.id
    LIMIT 1;

  RETURN QUERY
    SELECT p.id, p.q850_mode_id
    FROM class4.disconnect_policy p
    WHERE p.q850_mode_id <> 0
    ORDER BY p.id;
END;
$$;

CREATE FUNCTION switch22.load_q850_codes() RETURNS TABLE(o_id integer, o_namespace_id integer, o_code integer, o_q850_cause smallint, o_q850_text character varying)
    LANGUAGE plpgsql COST 10
    AS $$
BEGIN
  RETURN QUERY
    SELECT dc.id, dc.namespace_id, dc.code, dc.q850_cause, dc.q850_text
    FROM class4.disconnect_code dc
    WHERE dc.q850_cause IS NOT NULL
    ORDER BY dc.id;
END;
$$;

CREATE FUNCTION switch22.load_q850_code_overrides() RETURNS TABLE(o_policy_id integer, o_id integer, o_namespace_id integer, o_code integer, o_q850_cause smallint, o_q850_text character varying)
    LANGUAGE plpgsql COST 10
    AS $$
BEGIN
  RETURN QUERY
    SELECT dpc.policy_id, dc.id, dc.namespace_id, dc.code, dpc.q850_cause, dpc.q850_text
    FROM class4.disconnect_policy_code dpc
    JOIN class4.disconnect_code dc ON dc.id = dpc.code_id
    WHERE dpc.q850_cause IS NOT NULL
    ORDER BY dpc.id;
END;
$$;
    }
  end

  def down
    execute %q{
      DROP FUNCTION switch22.load_q850_code_overrides();
      DROP FUNCTION switch22.load_q850_codes();
      DROP FUNCTION switch22.load_q850_modes();

      alter table class4.disconnect_policy_code drop column q850_cause, drop column q850_text;
      alter table class4.disconnect_code drop column q850_cause, drop column q850_text;
      alter table class4.disconnect_policy drop column q850_mode_id;
      alter table sys.guiconfig drop column q850_mode_id;
    }
  end
end
