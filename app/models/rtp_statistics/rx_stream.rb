# frozen_string_literal: true

# == Schema Information
#
# Table name: rtp_statistics.rx_streams
# Database name: cdr
#
#  id                     :bigint(8)        not null, primary key
#  local_host             :inet
#  local_port             :integer(4)
#  local_tag              :string
#  remote_host            :inet
#  remote_port            :integer(4)
#  rx_bytes               :bigint(8)
#  rx_decode_errors       :bigint(8)
#  rx_packet_delta_max    :float(24)
#  rx_packet_delta_mean   :float(24)
#  rx_packet_delta_min    :float(24)
#  rx_packet_delta_std    :float(24)
#  rx_packet_jitter_max   :float(24)
#  rx_packet_jitter_mean  :float(24)
#  rx_packet_jitter_min   :float(24)
#  rx_packet_jitter_std   :float(24)
#  rx_packets             :bigint(8)
#  rx_payloads_relayed    :string           is an Array
#  rx_payloads_transcoded :string           is an Array
#  rx_rtcp_jitter_max     :float(24)
#  rx_rtcp_jitter_mean    :float(24)
#  rx_rtcp_jitter_min     :float(24)
#  rx_rtcp_jitter_std     :float(24)
#  rx_ssrc                :bigint(8)
#  rx_total_lost          :bigint(8)
#  stream_time_end        :timestamptz
#  stream_time_start      :timestamptz
#  time_start             :timestamptz      not null
#  gateway_external_id    :bigint(8)
#  gateway_id             :bigint(8)
#  node_id                :integer(4)
#  pop_id                 :integer(4)
#  tx_stream_id           :bigint(8)
#
# Indexes
#
#  rx_streams_local_tag_idx     (local_tag)
#  rx_streams_tx_stream_id_idx  (tx_stream_id)
#
class RtpStatistics::RxStream < Cdr::Base
  self.table_name = 'rtp_statistics.rx_streams'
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

  scope :no_rx, -> { where rx_packets: 0 }
  scope :rx_ssrc_hex, ->(value) { ransack(rx_ssrc_equals: value.hex).result }
  inet_within_scopes :remote_host, :local_host
  scope :rx_payloads_transcoded_include, ->(*names) { where.overlap(rx_payloads_transcoded: names.compact_blank) }
  scope :rx_payloads_relayed_include, ->(*names) { where.overlap(rx_payloads_relayed: names.compact_blank) }

  def display_name
    id.to_s
  end

  def self.ransackable_scopes(_auth_object = nil)
    %i[rx_ssrc_hex remote_host_within local_host_within rx_payloads_transcoded_include rx_payloads_relayed_include]
  end
end
