# frozen_string_literal: true

# Typed conditions on CDRs used by Report::CustomCdr, Report::IntervalCdr and their schedulers.
# Stored as jsonb in the same format as CdrExport#filters, keys are ransack predicates:
#   { "customer_id_in": [3], "duration_gteq": 10 }
class Report::CdrFilters < JsonAttributeModel
  include WithActiveModelArrayAttribute

  MULTI_VALUE_SEPARATOR = /[,\r\n]+/

  OPERATORS = {
    reference: %i[in not_in null],
    enum: %i[in not_in null],
    string: %i[eq not_eq cont not_cont start end in not_in null],
    integer: %i[eq not_eq gt gteq lt lteq in not_in null],
    decimal: %i[eq not_eq gt gteq lt lteq null],
    boolean: %i[eq null],
    inet: %i[covers null],
    tags: %i[eq contains_any contains_all contains_none null]
  }.freeze

  ARRAY_OPERATORS = %i[in not_in].freeze

  # Ransack silently ignores conditions on array columns, so they are applied separately.
  TAGS_SQL = {
    eq: '%<column>s @> ARRAY[?]::smallint[] AND %<column>s <@ ARRAY[?]::smallint[]',
    contains_any: '%<column>s && ARRAY[?]::smallint[]',
    contains_all: '%<column>s @> ARRAY[?]::smallint[]',
    contains_none: "NOT coalesce(%<column>s, '{}') && ARRAY[?]::smallint[]"
  }.freeze

  VALUE_TYPES = {
    reference: :big_integer,
    enum: :big_integer,
    string: :string,
    integer: :big_integer,
    decimal: :decimal,
    boolean: :boolean,
    inet: :string,
    tags: :big_integer
  }.freeze

  REFERENCES = {
    customer_id: { class_name: 'Contractor', path: '/contractors/search?q[customer_eq]=true' },
    customer_acc_id: { class_name: 'Account', path: '/accounts/search?q[contractor_customer_eq]=true' },
    customer_auth_id: { class_name: 'CustomersAuth', path: '/customers_auths/search' },
    vendor_id: { class_name: 'Contractor', path: '/contractors/search?q[vendor_eq]=true' },
    vendor_acc_id: { class_name: 'Account', path: '/accounts/search?q[contractor_vendor_eq]=true' },
    orig_gw_id: { class_name: 'Gateway', path: '/gateways/search?q[allow_origination_eq]=true' },
    term_gw_id: { class_name: 'Gateway', path: '/gateways/search?q[allow_termination_eq]=true' },
    src_country_id: { class_name: 'System::Country', path: '/system_countries/search' },
    src_network_id: { class_name: 'System::Network', path: '/system_networks/search' },
    dst_country_id: { class_name: 'System::Country', path: '/system_countries/search' },
    dst_network_id: { class_name: 'System::Network', path: '/system_networks/search' }
  }.freeze

  ENUMS = {
    rateplan_id: -> { Routing::Rateplan.order(:name).pluck(:id, :name).to_h },
    routing_group_id: -> { Routing::RoutingGroup.order(:name).pluck(:id, :name).to_h },
    routing_plan_id: -> { Routing::RoutingPlan.order(:name).pluck(:id, :name).to_h },
    src_area_id: -> { Routing::Area.order(:name).pluck(:id, :name).to_h },
    dst_area_id: -> { Routing::Area.order(:name).pluck(:id, :name).to_h },
    routing_tag_ids: -> { Routing::RoutingTag.order(:name).pluck(:id, :name).to_h },
    node_id: -> { Node.order(:name).pluck(:id, :name).to_h },
    pop_id: -> { Pop.order(:name).pluck(:id, :name).to_h },
    disconnect_initiator_id: -> { Cdr::Cdr::DISCONNECT_INITIATORS },
    destination_rate_policy_id: -> { Routing::DestinationRatePolicy::POLICIES }
  }.freeze

  FIELDS = {
    **REFERENCES.transform_values { :reference },
    **ENUMS.transform_values { :enum },
    routing_tag_ids: :tags,

    success: :boolean,
    is_last_cdr: :boolean,
    duration: :integer,
    customer_duration: :integer,
    vendor_duration: :integer,
    routing_attempt: :integer,
    routing_delay: :decimal,
    pdd: :decimal,
    rtt: :decimal,
    customer_price: :decimal,
    customer_price_no_vat: :decimal,
    vendor_price: :decimal,
    profit: :decimal,

    src_prefix_in: :string,
    dst_prefix_in: :string,
    src_prefix_routing: :string,
    dst_prefix_routing: :string,
    src_prefix_out: :string,
    dst_prefix_out: :string,
    src_name_in: :string,
    src_name_out: :string,
    diversion_in: :string,
    diversion_out: :string,
    p_charge_info_in: :string,
    lrn: :string,

    internal_disconnect_code: :integer,
    internal_disconnect_reason: :string,
    lega_disconnect_code: :integer,
    lega_disconnect_reason: :string,
    legb_disconnect_code: :integer,
    legb_disconnect_reason: :string,
    lega_user_agent: :string,
    legb_user_agent: :string,

    auth_orig_ip: :inet,
    sign_orig_ip: :string,
    sign_orig_port: :integer,
    sign_orig_local_ip: :string,
    sign_orig_local_port: :integer,
    sign_term_ip: :string,
    sign_term_port: :integer,
    sign_term_local_ip: :string,
    sign_term_local_port: :integer,
    local_tag: :string,
    orig_call_id: :string,
    term_call_id: :string,

    destination_id: :integer,
    destination_prefix: :string,
    destination_fee: :decimal,
    destination_initial_rate: :decimal,
    destination_next_rate: :decimal,
    destination_initial_interval: :integer,
    destination_next_interval: :integer,
    destination_reverse_billing: :boolean,
    dialpeer_id: :integer,
    dialpeer_prefix: :string,
    dialpeer_fee: :decimal,
    dialpeer_initial_rate: :decimal,
    dialpeer_next_rate: :decimal,
    dialpeer_initial_interval: :integer,
    dialpeer_next_interval: :integer,
    dialpeer_reverse_billing: :boolean,

    customer_external_id: :integer,
    customer_acc_external_id: :integer,
    customer_auth_external_id: :integer,
    customer_auth_external_type: :string,
    vendor_external_id: :integer,
    vendor_acc_external_id: :integer,
    orig_gw_external_id: :integer,
    term_gw_external_id: :integer
  }.freeze

  Condition = Struct.new(:name, :field, :operator, :value, keyword_init: true)

  CONDITIONS = FIELDS.flat_map do |field, kind|
    OPERATORS.fetch(kind).map { |operator| ["#{field}_#{operator}", [field, operator]] }
  end.to_h.freeze

  def self.array_condition?(field, operator)
    ARRAY_OPERATORS.include?(operator) || (FIELDS[field] == :tags && operator != :null)
  end

  CONDITIONS.each do |name, (field, operator)|
    if array_condition?(field, operator)
      attribute name, VALUE_TYPES.fetch(FIELDS[field]), array: { reject_blank: true }
      define_method("#{name}=") do |value|
        value = value.split(MULTI_VALUE_SEPARATOR).map(&:strip) if value.is_a?(String)
        super(value)
      end
    else
      attribute name, operator == :null ? :boolean : VALUE_TYPES.fetch(FIELDS[field])
    end
  end

  validate :validate_known_conditions
  validate :validate_values

  # `success = false` is a condition, while JsonAttributeModel treats false as blank.
  def blank?
    filled_attributes.empty? && _unknown_attributes.empty?
  end

  # Used by CSV export
  def to_s
    to_json
  end

  # Values are returned as they were entered, so a rejected form can be shown again.
  # @return [Array<Condition>]
  def conditions
    CONDITIONS.filter_map do |name, (field, operator)|
      value = @attributes[name].value_before_type_cast
      Condition.new(name:, field:, operator:, value:) unless value.nil?
    end
  end

  def apply_to(scope)
    raise ArgumentError, "invalid filters: #{errors.full_messages.join(', ')}" if invalid?

    tags, regular = conditions.partition { |condition| FIELDS[condition.field] == :tags }
    scope = scope.ransack(as_json.slice(*regular.map(&:name))).result
    tags.each { |condition| scope = apply_tags(scope, condition) }
    scope
  end

  private

  def apply_tags(scope, condition)
    column = "cdr.cdr.#{condition.field}"
    value = attributes[condition.name]
    if condition.operator == :null
      return scope.where("coalesce(#{column}, '{}') #{value ? '=' : '<>'} '{}'")
    end

    sql = format(TAGS_SQL.fetch(condition.operator), column: column)
    scope.where(sql, *([value] * sql.count('?')))
  end

  def validate_known_conditions
    return if _unknown_attributes.empty?

    errors.add(:base, "#{_unknown_attributes.keys.join(', ')} not allowed")
  end

  # Type cast turns garbage into 0 or nil, and nil condition would silently widen the report.
  def validate_values
    conditions.each do |condition|
      kind = condition.operator == :null ? :boolean : FIELDS[condition.field]
      array = self.class.array_condition?(condition.field, condition.operator)
      values = array ? condition.value : [condition.value]
      valid = values.is_a?(Array) && !values.empty? && values.all? { |value| valid_value?(kind, value) }
      errors.add(:base, "#{condition.name} has invalid value") unless valid
    end
  end

  def valid_value?(kind, value)
    return false unless value.is_a?(String) || value.is_a?(Numeric) || value == true || value == false

    value = value.is_a?(BigDecimal) ? value.to_s('F') : value.to_s
    case kind
    when :reference, :enum, :integer then value.match?(/\A-?\d{1,18}\z/)
    when :tags then value.match?(/\A\d{1,5}\z/) && value.to_i <= ApplicationRecord::PG_MAX_SMALLINT
    when :decimal then value.match?(/\A-?\d{1,18}(\.\d{1,18})?\z/)
    when :boolean then %w[true false].include?(value)
    when :inet then valid_inet?(value)
    else value.present? && value.exclude?("\0")
    end
  end

  def valid_inet?(value)
    return false unless value.match?(%r{\A[\h.:]+(/\d{1,3})?\z})

    IPAddr.new(value).present?
  rescue IPAddr::Error
    false
  end
end
