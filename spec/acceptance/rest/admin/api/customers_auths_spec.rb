# frozen_string_literal: true

require 'rspec_api_documentation/dsl'

RSpec.resource 'Customer Auths' do
  include_context :acceptance_admin_user
  let(:type) { 'customers-auths' }

  required_params = %i[name ip]
  optional_params = %i[
    enabled reject-calls src-rewrite-rule src-rewrite-result dst-rewrite-rule dst-rewrite-result src-prefix dst-prefix x-yeti-auth
    capacity uri-domain src-name-rewrite-rule src-name-rewrite-result diversion-rewrite-rule
    diversion-rewrite-result allow-receive-rate-limit send-billing-information
    enable-audio-recording src-number-radius-rewrite-rule src-number-radius-rewrite-result
    dst-number-radius-rewrite-rule dst-number-radius-rewrite-result from-domain to-domain
    tag-action-value check-account-balance require-incoming-auth dump-level-id
    external-id external-type variables diversion-policy-id src-numberlist-use-diversion transport-protocol-id
    src-number-field-id dst-number-field-id src-name-field-id
    forward-on-dst-rewrite forward-diversion-reason forward-send-181
  ]

  required_relationships = %i[customer rateplan routing-plan gateway account]
  optional_relationships = %i[
    pop dst-numberlist src-numberlist radius-auth-profile radius-accounting-profile
    tag-action
  ]

  get '/api/rest/admin/customers-auths' do
    jsonapi_filters Api::Rest::Admin::CustomersAuthResource._allowed_filters

    before { create_list(:customers_auth, 2) }

    example_request 'get listing' do
      expect(status).to eq(200)
    end
  end

  get '/api/rest/admin/customers-auths/:id' do
    let(:id) { create(:customers_auth).id }

    example_request 'get specific entry' do
      expect(status).to eq(200)
    end
  end

  post '/api/rest/admin/customers-auths' do
    parameter :type, 'Resource type (customers-auths)', scope: :data, required: true

    jsonapi_attributes(required_params, optional_params)
    jsonapi_relationships(required_relationships, optional_relationships)

    let!(:contractor) { create(:contractor, customer: true) }

    let(:name) { 'name' }
    let(:enabled) { true }
    let(:'reject-calls') { false }
    let(:ip) { '0.0.0.0' }
    let(:'dump-level-id') { CustomersAuth::DUMP_LEVEL_CAPTURE_ALL }
    let(:'diversion-policy-id') { CustomersAuth::DIVERSION_POLICY_ACCEPT }
    let(:'src-numberlist-use-diversion') { true }
    let(:customer) { wrap_relationship(:contractors, contractor.id) }
    let(:rateplan) { wrap_relationship(:rateplans, create(:rateplan).id) }
    let(:'routing-plan') { wrap_relationship(:'routing-plans', create(:routing_plan).id) }
    let(:gateway) { wrap_relationship(:gateways, create(:gateway, contractor: contractor).id) }
    let(:account) { wrap_relationship(:accounts, create(:account, contractor: contractor).id) }
    let(:'external-id') { 123 }
    let(:'external-type') { 'test' }
    let(:variables) { { 'var1' => 'value1', 'var2' => 10 } }

    example_request 'create new entry' do
      expect(status).to eq(201)
    end
  end

  put '/api/rest/admin/customers-auths/:id' do
    parameter :type, 'Resource type (customers-auths)', scope: :data, required: true
    parameter :id, 'Customer Auth ID', scope: :data, required: true

    jsonapi_attributes(required_params, optional_params)

    let(:id) { create(:customers_auth).id }
    let(:name) { 'name' }
    let(:capacity) { 2 }

    example_request 'update values' do
      expect(status).to eq(200)
    end
  end

  delete '/api/rest/admin/customers-auths/:id' do
    let(:id) { create(:customers_auth).id }

    example_request 'delete entry' do
      expect(status).to eq(204)
    end
  end
end
