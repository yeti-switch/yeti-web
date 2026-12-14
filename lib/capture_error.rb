# frozen_string_literal: true

require_relative 'capture_error/base_methods'
require_relative 'capture_error/controller_methods'
require_relative 'capture_error/job_methods'

module CaptureError
  EXCEPTION_CTX_VAR_NAME = :@__capture_error_context

  class << self
    # Checks whether capture error enabled or not
    # @return [TrueClass,FalseClass]
    def enabled?
      YetiConfig.sentry.enabled
    end

    # Checks whether the current process is executing a Rake task.
    #
    # `defined?(::Rake)` is unreliable here: `Rake` is an ordinary Ruby constant
    # and gets loaded into long-running processes (puma, delayed_job, schedulers)
    # transitively via `Bundler.require`. `Rake.application.top_level_tasks` is
    # only populated when Rake is actually executing tasks.
    # @return [TrueClass,FalseClass]
    def rake_task_invocation?
      return false unless defined?(::Rake)

      ::Rake.application.top_level_tasks.any?
    end

    # Configures Sentry gem.
    # Use only once in initializer.
    def configure!
      require 'sentry-ruby'
      require 'sentry-rails'

      if defined?(Delayed::Job)
        require 'sentry-delayed_job'
      end

      Sentry.init do |sentry_config|
        sentry_config.dsn = YetiConfig.sentry.dsn
        sentry_config.release = Rails.configuration.app_build_info.fetch('version', 'unknown')
        sentry_config.environment = YetiConfig.sentry.environment
        sentry_config.sdk_logger = Rails.logger
        sentry_config.inspect_exception_causes_for_exclusion = false

        # use Rails' parameter filter to sanitize the event
        sentry_config.before_send = build_before_send

        # Usage of an async option is discouraged by sentry-ruby developers.
        # By default sentry will create its own background workers to send sentry events.
        # See https://github.com/getsentry/sentry-ruby/issues/1522
        # and https://docs.sentry.io/platforms/ruby/configuration/options/#optional-settings
        configure_data_collection(sentry_config.data_collection)
        sentry_config.breadcrumbs_logger = %i[http_logger active_support_logger]
        sentry_config.project_root = Rails.root.to_s
        sentry_config.trusted_proxies += Array(Rails.application.config.action_dispatch.trusted_proxies)
      end

      Sentry.set_tags(
        rails_env: Rails.env.to_s,
        node_name: YetiConfig.sentry.node_name
      )

      Sentry.set_user(
        ip_address: '{{auto}}'
      )

      ActiveSupport.on_load :action_controller do
        require 'sentry/rails/controller_transaction'
        include Sentry::Rails::ControllerTransaction
      end

      require 'sentry/rails/background_worker'

      # By default sentry thinks that any private IP address is a trusted proxy,
      # so it can't be real request ip_address.
      # But our admin UI accessible only in private subnet, and only localhost can be a proxy.
      # P.S. it's a proper way to redefine a constant without warning
      Sentry::Utils::RealIp.send(:remove_const, 'LOCAL_ADDRESSES')
      Sentry::Utils::RealIp.const_set 'LOCAL_ADDRESSES', ['127.0.0.1', '::1']
    end

    # Captures exception if sentry is enabled
    # @param exception [Exception]
    # @param context [Hash] exception context
    def capture(exception, context = {})
      unless enabled?
        Rails.logger.error { 'CaptureError.capture is disabled. Skipping exception.' }
        Rails.logger.error { "<#{exception.class}>: #{exception.message}" }
        return
      end

      with_capture_context(context, exception: exception) do
        Sentry.capture_exception(exception)
      end
    end

    # Captures message if sentry is enabled
    # @param message [String]
    # @param context [Hash] message context
    def capture_message(message, context)
      unless enabled?
        Rails.logger.error { "CaptureError.capture_message is disabled. Skipping message #{message.inspect}." }
        return
      end

      with_capture_context(context) do
        Sentry.capture_message(message)
      end
    end

    # Adds extra data for sentry if code raises within block.
    # @param context [Hash] additional context data for sentry
    def with_exception_context(context)
      yield
    rescue StandardError => e
      store_exception_context(e, context)
      raise e
    end

    # Retrieves extra data from exception.
    # Needed to extract stored extra exception context for sentry.
    # @param exception [Exception]
    # @return [Hash] extra data from exception (empty Hash if it's missing)
    def retrieve_exception_context(exception)
      if exception.instance_variable_defined?(EXCEPTION_CTX_VAR_NAME)
        exception.instance_variable_get(EXCEPTION_CTX_VAR_NAME)
      else
        {}
      end
    end

    # Adds extra data to exception.
    # Will be saved in extra exception context for sentry.
    # @param exception [Exception]
    # @param context [Hash] additional context data for sentry
    def store_exception_context(exception, context)
      old_context = retrieve_exception_context(exception)
      context = old_context.deep_merge(context) if old_context.present?
      exception.instance_variable_set(EXCEPTION_CTX_VAR_NAME, context)
    end

    def log_error(error, skip_backtrace: false)
      Rails.logger.error do
        msg = ["<#{error.class}>: #{error.message}"]
        msg.concat(error.backtrace) unless skip_backtrace
        msg.join("\n")
      end
      if error.cause && error.cause != error
        Rails.logger.error { 'caused by:' }
        log_error(error.cause, skip_backtrace: skip_backtrace)
      end
    end

    def with_clean_context(context)
      return yield unless enabled?

      Sentry.clone_hub_to_current_thread
      Sentry.with_scope do |scope|
        scope&.clear_breadcrumbs
        with_capture_context(context) { yield }
      end
    end

    private

    # Builds the `before_send` lambda that sanitizes events using Rails'
    # configured `filter_parameters` plus an explicit `Authorization` filter.
    #
    # Sentry-ruby 6 requires `before_send` to return a `Sentry::ErrorEvent`
    # (events that come back as `Hash` are dropped by `Sentry::Client#send_event`
    # with `Discarded event because before_send didn't return a Sentry::ErrorEvent`).
    # We therefore mutate the event in place via its public setters and return
    # the event itself.
    # @return [Proc]
    def build_before_send
      filters = [
        ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters),
        ActiveSupport::ParameterFilter.new(['Authorization'])
      ]
      lambda do |event, _hint = nil|
        filters.each { |filter| filter_event!(event, filter) }
        event
      end
    end

    def filter_event!(event, filter)
      event.user     = filter.filter(event.user)     if event.user.is_a?(Hash)
      event.extra    = filter.filter(event.extra)    if event.extra.is_a?(Hash)
      event.tags     = filter.filter(event.tags)     if event.tags.is_a?(Hash)
      event.contexts = filter.filter(event.contexts) if event.contexts.is_a?(Hash)

      return unless event.request

      request = event.request
      request.data         = filter.filter(request.data)         if request.data.is_a?(Hash)
      request.query_string = filter.filter(request.query_string) if request.query_string.is_a?(Hash)
      request.headers      = filter.filter(request.headers)      if request.headers.is_a?(Hash)
      request.env          = filter.filter(request.env)          if request.env.is_a?(Hash)
    end

    def configure_data_collection(data_collection)
      data_collection.user_info = true
      data_collection.http_headers.request.mode = :deny_list
      data_collection.http_headers.request.terms = nil
      data_collection.http_headers.response.mode = :deny_list
      data_collection.http_headers.response.terms = nil
      data_collection.http_bodies = [:incoming_request]
      data_collection.url_query_params = true
      data_collection.cookies = false
      data_collection.database_query_data = false
      data_collection.queues = false
    end

    def with_capture_context(context, exception: nil)
      Sentry.with_scope do |scope|
        if scope
          apply_exception_context(scope, exception) if exception
          apply_merged_context(scope, context)
          apply_replace_context(scope, context)
        end
        yield
      end
    end

    # Here we add only keys that are replace current values.
    def apply_replace_context(scope, context)
      scope.set_user context[:user] if context[:user]
      scope.set_rack_env context[:rack_env] if context[:rack_env]
      scope.set_span context[:span] if context[:span]
      scope.set_level context[:level] if context[:level]
      scope.set_fingerprint context[:fingerprint] if context[:fingerprint]
    end

    # Here we add only keys that are merges with current values.
    def apply_merged_context(scope, context)
      scope.set_tags context[:tags] if context[:tags]
      scope.set_extras context[:extra] if context[:extra]
      scope.add_breadcrumb context[:breadcrumb] if context[:breadcrumb]
      scope.set_contexts context[:context] if context[:context]
      scope.set_transaction_name context[:transaction] if context[:transaction]
      scope.add_event_processor context[:event_processor] if context[:event_processor]
    end

    def apply_exception_context(scope, exception)
      context = retrieve_exception_context(exception)
      apply_merged_context(scope, context) if context.present?
    end
  end
end
