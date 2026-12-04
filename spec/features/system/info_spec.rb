# frozen_string_literal: true

RSpec.describe 'Info' do
  subject do
    visit info_path
  end

  include_context :login_as_admin
  let(:info_page) { ActiveAdminPages::InfoPage.new }

  # Text of a config value in an attributes row: nil and blank values read as Empty.
  def shown_text(value)
    return 'Yes' if value == true
    return 'No' if value == false

    value.presence&.to_s || 'Empty'
  end

  it 'renders page' do
    subject
    expect(page).to have_content 'TOP10 tables in Routing database'
  end

  context 'when show_config_info = true' do
    before { allow(YetiConfig).to receive(:show_config_info).and_return(true) }

    it 'renders page' do
      subject

      config_table = info_page.config_attributes_table
      expect(config_table).to have_row(:keep_expired_destinations_days, exact_text: shown_text(YetiConfig.keep_expired_destinations_days))
      expect(config_table).to have_row(:keep_expired_dialpeers_days, exact_text: shown_text(YetiConfig.keep_expired_dialpeers_days))
      expect(config_table).to have_row(:keep_balance_notifications_days, exact_text: shown_text(YetiConfig.keep_balance_notifications_days))
      expect(config_table).to have_row(:calls_monitoring)
      expect(config_table).to have_row(:write_account_stats, exact_text: shown_text(YetiConfig.calls_monitoring.write_account_stats))
      expect(config_table).to have_row(:write_gateway_stats, exact_text: shown_text(YetiConfig.calls_monitoring.write_gateway_stats))
      expect(config_table).to have_row(:api)
      expect(config_table).to have_row(:token_lifetime, exact_text: shown_text(YetiConfig.api.token_lifetime))
      expect(config_table).to have_row(:customer)
      expect(config_table).to have_row(:token_lifetime, exact_text: shown_text(YetiConfig.api.customer.token_lifetime))
      expect(config_table).to have_row(:call_jwt_lifetime, exact_text: shown_text(YetiConfig.api.customer.call_jwt_lifetime))
      expect(config_table).to have_row(:outgoing_cdr_hide_fields, exact_text: shown_text(YetiConfig.api.customer.outgoing_cdr_hide_fields))
      expect(config_table).to have_row(:outgoing_statistics_use_customer_duration, exact_text: shown_text(YetiConfig.api.customer.outgoing_statistics_use_customer_duration))
      expect(config_table).to have_row(:incoming_cdr_hide_fields, exact_text: shown_text(YetiConfig.api.customer.incoming_cdr_hide_fields))
      expect(config_table).to have_row(:incoming_statistics_use_vendor_duration, exact_text: shown_text(YetiConfig.api.customer.incoming_statistics_use_vendor_duration))
      expect(config_table).to have_row(:cdr_export)
      expect(config_table).to have_row(:dir_path, exact_text: shown_text(YetiConfig.cdr_export.dir_path))
      expect(config_table).to have_row(:delete_url, exact_text: shown_text(YetiConfig.cdr_export.delete_url))
      expect(config_table).to have_row(:role_policy)
      expect(config_table).to have_row(:when_no_config, exact_text: shown_text(YetiConfig.role_policy.when_no_config))
      expect(config_table).to have_row(:when_no_policy_class, exact_text: shown_text(YetiConfig.role_policy.when_no_policy_class))
      expect(config_table).to have_row(:partition_remove_delay)
      expect(config_table).to have_row(:cdr_cdr, exact_text: YetiConfig.partition_remove_delay['cdr.cdr'] || 'Empty')
      expect(config_table).to have_row(:auth_log_auth_log, exact_text: YetiConfig.partition_remove_delay['auth_log.auth_log'] || 'Empty')
      expect(config_table).to have_row(:rtp_statistics_rx_streams, exact_text: YetiConfig.partition_remove_delay['rtp_statistics.rx_streams'] || 'Empty')
      expect(config_table).to have_row(:rtp_statistics_tx_streams, exact_text: YetiConfig.partition_remove_delay['rtp_statistics.tx_streams'] || 'Empty')
      expect(config_table).to have_row(:logs_api_requests, exact_text: YetiConfig.partition_remove_delay['logs.api_requests'] || 'Empty')
      expect(config_table).to have_row(:prometheus)
      expect(config_table).to have_row(:enabled, exact_text: YetiConfig.prometheus.enabled ? 'Yes' : 'No')
      expect(config_table).to have_row(:default_labels)
      expect(config_table).to have_row(:host, exact_text: shown_text(YetiConfig.prometheus.host))
      expect(config_table).to have_row(:sentry)
      expect(config_table).to have_row(:enabled, exact_text: YetiConfig.sentry.enabled ? 'Yes' : 'No')
      expect(config_table).to have_row(:node_name, exact_text: shown_text(YetiConfig.sentry.node_name))
      expect(config_table).to have_row(:environment, exact_text: shown_text(YetiConfig.sentry.environment))
      expect(config_table).to have_row(:versioning_disable_for_models, text: YetiConfig.versioning_disable_for_models.join("\n").presence || 'Empty')
    end
  end

  context 'when show_config_info = false' do
    before { allow(YetiConfig).to receive(:show_config_info).and_return(false) }

    it 'renders page' do
      subject

      expect(page).to have_no_selector(:active_admin_panel, 'Yeti-web config')
    end
  end

  context 'when show_config_info = nil' do
    before { allow(YetiConfig).to receive(:show_config_info).and_return(nil) }

    it 'renders page' do
      subject

      expect(page).to have_no_selector(:active_admin_panel, 'Yeti-web config')
    end
  end
end
