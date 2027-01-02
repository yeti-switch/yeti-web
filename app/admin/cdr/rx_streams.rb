# frozen_string_literal: true

ActiveAdmin.register RtpStatistics::RxStream, as: 'RtpRxStreams' do
  menu parent: 'CDR', label: 'RTP RX Streams', priority: 96

  actions :index, :show
  config.batch_actions = false
  config.sort_order = 'id_desc'

  acts_as_export :id,
                 :time_start,
                 :stream_time_start,
                 :stream_time_end,
                 [:gateway_name, proc { |row| row.gateway.try(:name) }],
                 :gateway_external_id,
                 [:node_name, proc { |row| row.node.try(:name) }],
                 [:pop_name, proc { |row| row.pop.try(:name) }],
                 :local_tag,
                 :tx_stream_id,
                 :rx_ssrc,
                 :remote_host,
                 :remote_port,
                 :local_host,
                 :local_port,
                 :rx_packets,
                 :rx_bytes,
                 :rx_total_lost,
                 :rx_payloads_transcoded,
                 :rx_payloads_relayed,
                 :rx_decode_errors,
                 :rx_packet_delta_min,
                 :rx_packet_delta_max,
                 :rx_packet_delta_mean,
                 :rx_packet_delta_std,
                 :rx_packet_jitter_min,
                 :rx_packet_jitter_max,
                 :rx_packet_jitter_mean,
                 :rx_packet_jitter_std,
                 :rx_rtcp_jitter_min,
                 :rx_rtcp_jitter_max,
                 :rx_rtcp_jitter_mean,
                 :rx_rtcp_jitter_std

  with_default_params do
    params[:q] = { time_start_gteq_datetime_picker: 0.days.ago.beginning_of_day }
    nil # suppress the "only today's RTP streams" flash notice (default filter still applies)
  end

  controller do
    def scoped_collection
      super.preload(:pop, :node, :gateway)
    end
  end

  scope :all, show_count: false, default: true
  scope :no_rx, show_count: false

  filter :id
  filter :time_start, as: :date_time_range
  filter :stream_time_start, as: :date_time_range
  filter :stream_time_end, as: :date_time_range
  filter :tx_stream_id
  filter :local_tag
  filter :pop
  filter :node
  filter :gateway,
         input_html: { class: 'tom-select-ajax', 'data-path': '/gateways/search' },
         collection: proc {
           resource_id = params.fetch(:q, {})[:gateway_id_eq]
           resource_id ? Gateway.where(id: resource_id) : []
         }
  filter :gateway_external_id
  filter :remote_host_within, as: :string, label: 'Remote host'
  filter :remote_port
  filter :local_host_within, as: :string, label: 'Local host'
  filter :local_port
  filter :rx_ssrc, as: :numeric, filters: %i[hex equals]
  filter :rx_packets
  filter :rx_bytes
  filter :rx_total_lost
  filter :rx_payloads_transcoded_include,
         as: :select,
         label: 'Rx payloads transcoded',
         collection: proc { Codec.payload_names },
         input_html: { class: 'tom-select', multiple: true }
  filter :rx_payloads_relayed_include,
         as: :select,
         label: 'Rx payloads relayed',
         collection: proc { Codec.payload_names },
         input_html: { class: 'tom-select', multiple: true }
  filter :rx_decode_errors
  filter :rx_packet_delta_min
  filter :rx_packet_delta_max
  filter :rx_packet_delta_mean
  filter :rx_packet_delta_std
  filter :rx_packet_jitter_min
  filter :rx_packet_jitter_max
  filter :rx_packet_jitter_mean
  filter :rx_packet_jitter_std
  filter :rx_rtcp_jitter_min
  filter :rx_rtcp_jitter_max
  filter :rx_rtcp_jitter_mean
  filter :rx_rtcp_jitter_std

  index do
    id_column
    column :tx_stream_id
    column :local_tag

    column :time_start
    column :stream_time_start
    column :stream_time_end
    column :pop
    column :node
    column :gateway
    column :gateway_external_id

    column :rx_ssrc do |c|
      c.rx_ssrc.nil? ? '' : "0x#{c.rx_ssrc.to_s(16).upcase}" ## to HEX
    end

    column :remote_host
    column :remote_port
    column :local_host
    column :local_port
    column :rx_packets
    column :rx_bytes
    column :rx_total_lost
    column :rx_payloads_transcoded
    column :rx_payloads_relayed
    column :rx_decode_errors
    column :rx_packet_delta_min
    column :rx_packet_delta_max
    column :rx_packet_delta_mean
    column :rx_packet_delta_std
    column :rx_packet_jitter_min
    column :rx_packet_jitter_max
    column :rx_packet_jitter_mean
    column :rx_packet_jitter_std
    column :rx_rtcp_jitter_min
    column :rx_rtcp_jitter_max
    column :rx_rtcp_jitter_mean
    column :rx_rtcp_jitter_std
  end

  show do
    attributes_table do
      row :id
      row :tx_stream_id
      row :local_tag
      row :time_start
      row :stream_time_start
      row :stream_time_end
      row :pop
      row :node
      row :gateway
      row :gateway_external_id
      row :rx_ssrc do |c|
        c.rx_ssrc.nil? ? '' : "0x#{c.rx_ssrc.to_s(16).upcase}" ## to HEX
      end
      row :remote_host
      row :remote_port
      row :local_host
      row :local_port
      row :rx_packets
      row :rx_bytes
      row :rx_total_lost
      row :rx_payloads_transcoded
      row :rx_payloads_relayed
      row :rx_decode_errors
      row :rx_packet_delta_min
      row :rx_packet_delta_max
      row :rx_packet_delta_mean
      row :rx_packet_delta_std
      row :rx_packet_jitter_min
      row :rx_packet_jitter_max
      row :rx_packet_jitter_mean
      row :rx_packet_jitter_std
      row :rx_rtcp_jitter_min
      row :rx_rtcp_jitter_max
      row :rx_rtcp_jitter_mean
      row :rx_rtcp_jitter_std
    end
  end
end
