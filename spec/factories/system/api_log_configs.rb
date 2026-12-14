# frozen_string_literal: true

# == Schema Information
#
# Table name: sys.api_log_config
# Database name: primary
#
#  id         :integer(4)       not null, primary key
#  controller :string           not null
#
# Unique Constraints
#
#  api_log_config_controller_key  (controller)
#

FactoryBot.define do
  factory :api_log_config, class: 'System::ApiLogConfig' do
    sequence(:controller) { |n| "Api::Rest::Private::RateplansController_#{n}" }
  end
end
