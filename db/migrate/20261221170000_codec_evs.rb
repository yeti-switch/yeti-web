# frozen_string_literal: true

# EVS (3GPP TS 26.441-26.451) in the codec table, so that codec groups can
# offer it; its SDP parameters (TS 26.445 A.3) go in the codec group entry's
# format parameters.
class CodecEvs < ActiveRecord::Migration[7.2]
  def up
    execute %q{
      insert into class4.codecs(id,name) values (29,'EVS/16000');
    }
  end

  def down
    execute %q{
      delete from class4.codecs where id = 29;
    }
  end
end
