# frozen_string_literal: true

class Api::Rest::Admin::DisconnectPolicyResource < ::BaseResource
  attributes :name, :q850_mode_id

  paginator :paged

  filter :name # DEPRECATED

  ransack_filter :name, type: :string
  ransack_filter :q850_mode_id, type: :number
end
