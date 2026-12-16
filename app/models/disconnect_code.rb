# frozen_string_literal: true

# == Schema Information
#
# Table name: class4.disconnect_code
# Database name: primary
#
#  id                        :integer(4)       not null, primary key
#  code                      :integer(4)       not null
#  pass_reason_to_originator :boolean          default(FALSE), not null
#  q850_cause                :integer(2)
#  q850_text                 :string
#  reason                    :string           not null
#  rewrited_code             :integer(4)
#  rewrited_reason           :string
#  silently_drop             :boolean          default(FALSE), not null
#  stop_hunting              :boolean          default(TRUE), not null
#  store_cdr                 :boolean          default(TRUE), not null
#  success                   :boolean          default(FALSE), not null
#  successnozerolen          :boolean          default(FALSE), not null
#  namespace_id              :integer(4)       not null
#
# Indexes
#
#  disconnect_code_code_success_successnozerolen_idx  (code,success,successnozerolen)
#
# Foreign Keys
#
#  disconnect_code_namespace_id_fkey  (namespace_id => disconnect_code_namespace.id)
#

class DisconnectCode < ApplicationRecord
  self.table_name = 'class4.disconnect_code'

  belongs_to :namespace, class_name: 'DisconnectCodeNamespace', foreign_key: 'namespace_id'

  def display_name
    "#{namespace_name}/#{code} - #{reason} | #{id}"
  end

  include WithPaperTrail

  include Yeti::StateUpdater
  self.state_names = ['translations']

  validates :q850_cause, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 127 },
                         allow_nil: true

  def q850_cause_name
    System::Q850::CAUSES[q850_cause] || q850_cause&.to_s
  end

  NS_TM  = 0
  NS_TS  = 1
  NS_SIP = 2
  NS_RADIUS = 3
  NSS = {
    NS_TM => 'TM',
    NS_TS => 'TS',
    NS_SIP => 'SIP',
    NS_RADIUS => 'Radius'
  }.freeze

  DC_NO_CUSTOMER_AUTH_MATCHED = 110
  DC_CUSTOMER_AUTH_REJECT = 8004
  DC_NO_ENOUGH_CUSTOMER_BALANCE = 8000
  DC_NO_ROUTES = 113
  DC_NO_DESTINATION_WITH_APPROPRIATE_RATE = 8006
  DC_IDENTITY_REQUIRED = 8018
  DC_IDENTITY_INVALID = 8019
  DC_PAI_REQUIRED = 8020

  def namespace_name
    NSS[namespace_id]
  end

  scope :search_for, lambda { |term|
    where(
      'disconnect_code.id::varchar ILIKE :t OR disconnect_code.code::varchar ILIKE :t ' \
      'OR disconnect_code.reason ILIKE :t',
      t: "%#{term}%"
    )
  }

  def self.ransackable_scopes(_auth_object = nil)
    %i[search_for]
  end
end
