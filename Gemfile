# frozen_string_literal: true

source 'https://rubygems.org'

# Core
gem 'activemodel-serializers-xml'
gem 'active_record_extended'
gem 'activerecord-import'
gem 'pg'
gem 'pg_advisory_lock', git: 'https://github.com/didww/pg_advisory_lock.git'
gem 'pg_sql_caller', git: 'https://github.com/didww/pg_sql_caller.git'
gem 'rack'
gem 'rails', '~> 8.1.0'
gem 'responders'

# Authentication
gem 'activeadmin-oidc', '~> 3.0'
gem 'devise', '>= 4.6.0'
gem 'doorkeeper', '~> 5.9'
# OIDC layer on top of Doorkeeper: id_token, /.well-known/openid-configuration,
# JWKS and userinfo. Always configured (it has to be — see
# config/initializers/doorkeeper_openid_connect.rb), but exposes nothing unless
# YetiConfig.oauth.oidc.enabled.
gem 'doorkeeper-openid_connect', '~> 1.10'
gem 'ostruct', '~> 0.6.3'

# Seamless JWT authentication for Rails API
gem 'jwt'

gem 'jquery-ui-rails'

# ActiveAdmin
gem 'activeadmin'
gem 'active_admin_date_range_preset', github: 'activeadmin-plugins/active_admin_date_range_preset'
gem 'active_admin_datetimepicker'
gem 'active_admin_import'
gem 'active_admin_scoped_collection_actions', github: 'yeti-switch/active_admin_scoped_collection_actions', branch: 'confirmation_with_summary'
gem 'active_admin_theme', github: 'activeadmin-plugins/active_admin_theme', branch: 'master'
gem 'draper'
gem 'ransack'

gem 'jrpc', github: 'didww/jrpc'

gem 'active_admin_sidebar', '~> 3.0'

# XLS generation
# can be switched back to the original repo after ruby 3 fix PR merged
# https://github.com/livingsocial/excelinator/pull/19
gem 'excelinator', github: 'senid231/excelinator', branch: 'ruby3-fix'

# REST API
# Fork of release-0-9 with Rails 8.1 support: upstream passes route options positionally,
# which the 8.1 route mapper rejects, and still calls the removed ActiveSupport::Deprecation.warn.
gem 'jsonapi-resources', github: 'yeti-switch/jsonapi-resources', branch: 'release-0-9-rails-8-1'

# gem 'activeadmin_async_export'

# Ext
gem 'validates_timeliness', '~> 8.0.0'

# Sandboxed templating for admin-editable email templates.
# Deliberately not ERB: templates are stored in the DB and edited via admin UI,
# so the engine must not be able to execute arbitrary ruby.
gem 'liquid', '~> 5.13'

# Object-oriented authorization for Rails applications
gem 'pundit'

gem 'paper_trail'
gem 'parallel'

# Assets
gem 'sass-rails'
gem 'sprockets'
# See https://github.com/sstephenson/execjs#readme for more supported runtimes
# gem 'chosen-rails', '1.5.2', require: 'chosen-rails/engine'
gem 'font-awesome-rails'
gem 'jquery-rails'
gem 'jquery-tablesorter'
gem 'tom-select-rails', '~> 2.5'

gem 'mini_racer'
gem 'rails-html-sanitizer', '>= 1.6.1'
gem 'uglifier', '>= 1.3'

# Server Tools
gem 'daemons'
gem 'delayed_job_active_record'
gem 'puma', '~> 8.0'
gem 'puma_worker_killer'
gem 'zip-zip'

gem 'pgq_prometheus', require: false

# CDR processor dependencies
gem 'bunny', require: false
gem 'httpx', require: false
gem 'prometheus_exporter', github: 'didww/prometheus_exporter', branch: 'didww', require: false
gem 'sentry-delayed_job', require: false
gem 'sentry-rails', require: false
gem 'sentry-ruby', require: false

gem 'rufus-scheduler', require: false

# Easiest way to add multi-environment yaml settings to Rails, Sinatra, Pandrino and other Ruby projects.
# https://github.com/rubyconfig/config
gem 'config', require: false
gem 'dry-validation', '~> 1.0', require: false

group :development do
  gem 'annotaterb'
  gem 'listen', require: false
end

group :development, :test do
  gem 'awesome_print'
  gem 'bullet'
  gem 'byebug'

  gem 'brakeman', require: false
  gem 'bundler-audit', require: false
  gem 'factory_bot_rails'
  gem 'parallel_tests'
  gem 'rspec_api_documentation', github: 'stitchfix/rspec_api_documentation'
  gem 'rspec-rails'
  gem 'rubocop', require: false
  gem 'rubocop-performance', require: false
  gem 'rubocop-rails', require: false
  gem 'rubocop-rspec', require: false
end

group :test do
  gem 'active_admin_page_objects', github: 'activeadmin-plugins/active_admin_page_objects', tag: 'v1.2.1', require: false
  gem 'bunny-mock'
  gem 'capybara'
  gem 'capybara_active_admin', github: 'activeadmin-plugins/capybara_active_admin', require: false
  gem 'capybara-screenshot'
  gem 'cuprite'
  gem 'database_consistency', require: false
  gem 'ferrum'
  gem 'shoulda-matchers'
  gem 'simplecov', require: false
  gem 'simplecov-cobertura', '~> 3.1', require: false
  gem 'site_prism', '~> 6.0'
  gem 'webmock'
end
gem 'bootsnap', require: false

gem 'httparty', '>= 0.24.0'

gem 'matrix', '~> 0.4.2'

gem 'net-smtp'

gem 'webrick', require: false

gem 'cronex'

# Ruby 4.0 dropped cgi from the default gems (only cgi/escape survives), but
# click_house's logging middleware still calls CGI.parse and upstream is unmaintained.
gem 'cgi'
gem 'click_house'

gem 'aws-sdk-s3', require: false
gem 'cryptomus', '~> 0.2.2'
gem 'opentelemetry-exporter-otlp'
gem 'opentelemetry-instrumentation-all'
gem 'opentelemetry-sdk'
gem 'rails_semantic_logger', require: false
gem 'semantic_logger', github: 'dmitry-sinina/semantic_logger', branch: 'ndjson_formatter', require: false
