# frozen_string_literal: true

# == Schema Information
#
# Table name: notifications.event_subscriptions
# Database name: primary
#
#  id      :integer(4)       not null, primary key
#  event   :string           not null
#  send_to :integer(4)       is an Array
#  url     :string
#
# Unique Constraints
#
#  alerts_event_key  (event)
#

FactoryBot.define do
  factory :event_subscription, class: 'System::EventSubscription' do
    sequence(:event) { |n| "DialpeerLocked #{n}" }
  end
end
