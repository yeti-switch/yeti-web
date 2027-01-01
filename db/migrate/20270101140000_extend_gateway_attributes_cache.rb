# frozen_string_literal: true

class ExtendGatewayAttributesCache < ActiveRecord::Migration[7.2]
  def up
    execute %q{
      SET LOCAL lock_timeout = '1s';

      ALTER TABLE class4.gateways
        ADD COLUMN suppress_early_media_mode_id smallint NOT NULL DEFAULT 0,
        ADD COLUMN contact_params character varying[],
        ADD COLUMN contact_use_fqdn boolean NOT NULL DEFAULT false,
        ADD COLUMN via_use_fqdn boolean NOT NULL DEFAULT false,
        ADD COLUMN enable_via_alias boolean NOT NULL DEFAULT false;

      DROP FUNCTION switch22.load_aleg_gateway_attributes_cache();
      DROP FUNCTION switch22.load_bleg_gateway_attributes_cache();
    }

    execute %q{
CREATE FUNCTION switch22.load_aleg_gateway_attributes_cache() RETURNS TABLE(id bigint, ice_mode_id smallint, rtcp_mux_mode_id smallint, rtcp_feedback_mode_id smallint, allowed_methods character varying[], supported_tags character varying[], suppress_early_media_mode_id smallint, contact_params character varying[], contact_use_fqdn boolean, via_use_fqdn boolean)
    LANGUAGE plpgsql COST 10
    AS $$
BEGIN
  RETURN QUERY
    SELECT
      gw.id::bigint,
      gw.ice_mode_id,
      gw.rtcp_mux_mode_id,
      gw.rtcp_feedback_mode_id,
      gw.allowed_methods,
      gw.supported_tags,
      gw.suppress_early_media_mode_id,
      gw.contact_params,
      gw.contact_use_fqdn,
      gw.via_use_fqdn
    FROM class4.gateways gw
    ORDER BY gw.id;
END;
$$;
    }

    execute %q{
CREATE FUNCTION switch22.load_bleg_gateway_attributes_cache() RETURNS TABLE(id bigint, throttling_codes character varying[], throttling_threshold_start real, throttling_threshold_end real, throttling_window smallint, throttling_minimum_calls smallint, transfer_append_headers_req character varying[], transfer_tel_uri_host character varying, ice_mode_id smallint, rtcp_mux_mode_id smallint, rtcp_feedback_mode_id smallint, allowed_methods character varying[], supported_tags character varying[], push_token character varying, suppress_early_media_mode_id smallint, contact_params character varying[], contact_use_fqdn boolean, via_use_fqdn boolean, enable_via_alias boolean)
    LANGUAGE plpgsql COST 10
    AS $$
BEGIN
  RETURN QUERY
    SELECT
      gw.id::bigint,
      gtp.codes as throttling_codes,
      gtp.threshold_start as throttling_threshold_start,
      gtp.threshold_end as throttling_threshold_end,
      gtp."window" as throttling_window,
      gtp.minimum_calls as throttling_minimum_calls,
      gw.transfer_append_headers_req,
      gw.transfer_tel_uri_host,
      gw.ice_mode_id,
      gw.rtcp_mux_mode_id,
      gw.rtcp_feedback_mode_id,
      gw.allowed_methods,
      gw.supported_tags,
      gw.push_token,
      gw.suppress_early_media_mode_id,
      gw.contact_params,
      gw.contact_use_fqdn,
      gw.via_use_fqdn,
      gw.enable_via_alias
    FROM class4.gateways gw
    LEFT JOIN class4.gateway_throttling_profiles gtp ON gtp.id = gw.throttling_profile_id
    ORDER BY gw.id;
END;
$$;
    }

    execute %q{
      UPDATE sys.states SET value = value + 1 WHERE key IN ('aleg_gateways_cache', 'bleg_gateways_cache');
    }
  end

  def down
    execute %q{
      SET LOCAL lock_timeout = '1s';

      DROP FUNCTION switch22.load_aleg_gateway_attributes_cache();
      DROP FUNCTION switch22.load_bleg_gateway_attributes_cache();

      ALTER TABLE class4.gateways
        DROP COLUMN suppress_early_media_mode_id,
        DROP COLUMN contact_params,
        DROP COLUMN contact_use_fqdn,
        DROP COLUMN via_use_fqdn,
        DROP COLUMN enable_via_alias;
    }

    execute %q{
CREATE FUNCTION switch22.load_aleg_gateway_attributes_cache() RETURNS TABLE(id bigint, ice_mode_id smallint, rtcp_mux_mode_id smallint, rtcp_feedback_mode_id smallint, allowed_methods character varying[], supported_tags character varying[])
    LANGUAGE plpgsql COST 10
    AS $$
BEGIN
  RETURN QUERY
    SELECT
      gw.id::bigint,
      gw.ice_mode_id,
      gw.rtcp_mux_mode_id,
      gw.rtcp_feedback_mode_id,
      gw.allowed_methods,
      gw.supported_tags
    FROM class4.gateways gw
    ORDER BY gw.id;
END;
$$;
    }

    execute %q{
CREATE FUNCTION switch22.load_bleg_gateway_attributes_cache() RETURNS TABLE(id bigint, throttling_codes character varying[], throttling_threshold_start real, throttling_threshold_end real, throttling_window smallint, throttling_minimum_calls smallint, transfer_append_headers_req character varying[], transfer_tel_uri_host character varying, ice_mode_id smallint, rtcp_mux_mode_id smallint, rtcp_feedback_mode_id smallint, allowed_methods character varying[], supported_tags character varying[], push_token character varying)
    LANGUAGE plpgsql COST 10
    AS $$
BEGIN
  RETURN QUERY
    SELECT
      gw.id::bigint,
      gtp.codes as throttling_codes,
      gtp.threshold_start as throttling_threshold_start,
      gtp.threshold_end as throttling_threshold_end,
      gtp."window" as throttling_window,
      gtp.minimum_calls as throttling_minimum_calls,
      gw.transfer_append_headers_req,
      gw.transfer_tel_uri_host,
      gw.ice_mode_id,
      gw.rtcp_mux_mode_id,
      gw.rtcp_feedback_mode_id,
      gw.allowed_methods,
      gw.supported_tags,
      gw.push_token
    FROM class4.gateways gw
    LEFT JOIN class4.gateway_throttling_profiles gtp ON gtp.id = gw.throttling_profile_id
    ORDER BY gw.id;
END;
$$;
    }

    execute %q{
      UPDATE sys.states SET value = value + 1 WHERE key IN ('aleg_gateways_cache', 'bleg_gateways_cache');
    }
  end
end
