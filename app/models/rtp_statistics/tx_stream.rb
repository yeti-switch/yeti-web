# frozen_string_literal: true

# == Schema Information
#
# Table name: rtp_statistics.tx_streams
# Database name: cdr
#
#  id                      :bigint(8)        not null, primary key
#  local_host              :inet
#  local_port              :integer(4)
#  local_tag               :string           not null
#  rtcp_rtt_max            :float(24)
#  rtcp_rtt_mean           :float(24)
#  rtcp_rtt_min            :float(24)
#  rtcp_rtt_std            :float(24)
#  rx_dropped_packets      :bigint(8)
#  rx_out_of_buffer_errors :bigint(8)
#  rx_rtp_parse_errors     :bigint(8)
#  rx_srtp_decrypt_errors  :bigint(8)
#  stream_time_end         :timestamptz
#  stream_time_start       :timestamptz
#  time_start              :timestamptz      not null
#  tx_bytes                :bigint(8)
#  tx_packets              :bigint(8)
#  tx_payloads_relayed     :string           is an Array
#  tx_payloads_transcoded  :string           is an Array
#  tx_rtcp_jitter_max      :float(24)
#  tx_rtcp_jitter_mean     :float(24)
#  tx_rtcp_jitter_min      :float(24)
#  tx_rtcp_jitter_std      :float(24)
#  tx_ssrc                 :bigint(8)
#  tx_total_lost           :integer(4)
#  gateway_external_id     :bigint(8)
#  gateway_id              :bigint(8)
#  node_id                 :integer(4)
#  pop_id                  :integer(4)
#
# Indexes
#
#  tx_streams_local_tag_idx  (local_tag)
#
class RtpStatistics::TxStream < Cdr::Base
  self.table_name = 'rtp_statistics.tx_streams'
  self.primary_key = :id

  include Partitionable
  include InetWithinScopeable
  self.pg_partition_name = 'PgPartition::Cdr'
  self.pg_partition_interval_type = PgPartition::INTERVAL_DAY
  self.pg_partition_depth_past = 3
  self.pg_partition_depth_future = 3

  belongs_to :gateway, class_name: 'Gateway', foreign_key: :gateway_id, optional: true
  belongs_to :pop, class_name: 'Pop', foreign_key: :pop_id
  belongs_to :node, class_name: 'Node', foreign_key: :node_id

  scope :no_tx, -> { where tx_packets: 0 }
  scope :tx_ssrc_hex, ->(value) { ransack(tx_ssrc_equals: value.hex).result }
  inet_within_scopes :local_host
  scope :tx_payloads_transcoded_include, ->(*names) { where.overlap(tx_payloads_transcoded: names.compact_blank) }
  scope :tx_payloads_relayed_include, ->(*names) { where.overlap(tx_payloads_relayed: names.compact_blank) }

  def display_name
    id.to_s
  end

  def self.ransackable_scopes(_auth_object = nil)
    %i[tx_ssrc_hex local_host_within tx_payloads_transcoded_include tx_payloads_relayed_include]
  end
end
