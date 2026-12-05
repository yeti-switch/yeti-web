# frozen_string_literal: true

class RemoveEmptyGatewayAppendHeaders < ActiveRecord::Migration[7.2]
  def up
    execute %q{
      update class4.gateways set
        orig_append_headers_req = array(select h from unnest(orig_append_headers_req) with ordinality u(h, n) where btrim(h) <> '' order by n),
        term_append_headers_req = array(select h from unnest(term_append_headers_req) with ordinality u(h, n) where btrim(h) <> '' order by n)
      where
        exists(select 1 from unnest(orig_append_headers_req) h where btrim(h) = '')
        or exists(select 1 from unnest(term_append_headers_req) h where btrim(h) = '');
    }
  end

  def down; end
end
