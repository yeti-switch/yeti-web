# frozen_string_literal: true

# == Schema Information
#
# Table name: reports.cdr_custom_report
# Database name: cdr
#
#  id          :integer(4)       not null, primary key
#  completed   :boolean          default(FALSE), not null
#  date_end    :timestamptz
#  date_start  :timestamptz
#  filters     :jsonb            not null
#  filters_old :string
#  group_by    :string           is an Array
#  send_to     :integer(4)       is an Array
#  created_at  :timestamptz
#  customer_id :integer(4)
#

class Report::CustomCdr < Cdr::Base
  self.table_name = 'reports.cdr_custom_report'

  # *NOTE* Creation from user input should be performed only through Report::CustomCdrForm
  # *NOTE* Creation from business logic should be performed only through CreateReport::CustomCdr

  CDR_COLUMNS = %i[
    customer_id
    vendor_id
    rateplan_id
    routing_group_id
    orig_gw_id
    term_gw_id
    customer_auth_id
    vendor_acc_id
    customer_acc_id
    disconnect_initiator_id
    destination_rate_policy_id
    node_id
    pop_id
    duration
    success
    dst_prefix_in
    dst_prefix_out
    src_prefix_in
    src_prefix_out
    time_start
    time_connect
    time_end
    auth_orig_ip
    sign_orig_ip
    sign_orig_port
    sign_orig_local_ip
    sign_orig_local_port
    sign_term_ip
    sign_term_port
    sign_term_local_ip
    sign_term_local_port

    destination_id
    destination_fee
    destination_initial_rate
    destination_next_rate
    destination_initial_interval
    destination_next_interval
    destination_reverse_billing

    dialpeer_id
    dialpeer_fee
    dialpeer_initial_rate
    dialpeer_next_rate
    dialpeer_initial_interval
    dialpeer_next_interval
    dialpeer_reverse_billing

    routing_attempt
    is_last_cdr
    lega_disconnect_code
    lega_disconnect_reason
    legb_disconnect_code
    legb_disconnect_reason
    internal_disconnect_code
    internal_disconnect_reason
    src_name_in
    src_name_out
    diversion_in
    diversion_out
    dst_country_id
    dst_network_id
    src_area_id
    dst_area_id
    src_network_id
    src_country_id
    lega_user_agent
    legb_user_agent
    p_charge_info_in
  ].freeze

  CDR_COLUMNS_CONSTANTS = {
    disconnect_initiator_id: %i[disconnect_initiator disconnect_initiator_name].freeze,
    destination_rate_policy_id: %i[destination_rate_policy destination_rate_policy_name].freeze
  }.freeze

  has_many :custom_data, class_name: 'Report::CustomData', foreign_key: :report_id, dependent: :delete_all
  belongs_to :customer, class_name: 'Contractor', foreign_key: :customer_id, optional: true

  validates :group_by, :date_start, :date_end, presence: true

  include GroupReportTools
  include WithCdrFilters
  setup_report_with(Report::CustomData)

  def display_name
    id.to_s
  end

  scope :group_by_any, ->(*values) { where.contains(group_by: values) }

  private

  def auto_column_constants
    CDR_COLUMNS_CONSTANTS
  end

  def self.ransackable_scopes(_auth_object = nil)
    %i[group_by_any]
  end
end
