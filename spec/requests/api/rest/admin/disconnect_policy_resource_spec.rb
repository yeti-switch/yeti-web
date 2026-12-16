# frozen_string_literal: true

RSpec.describe Api::Rest::Admin::DisconnectPoliciesController, type: :request do
  include_context :json_api_admin_helpers, type: :'disconnect-policies'

  describe 'GET /api/rest/admin/disconnect-policies' do
    subject do
      get json_api_request_path, params: nil, headers: json_api_request_headers
    end

    let!(:disconnect_policies) do
      DisconnectPolicy.all
    end

    include_examples :jsonapi_responds_with_pagination_links
    include_examples :returns_json_api_collection do
      let(:json_api_collection_ids) do
        disconnect_policies.map { |r| r.id.to_s }
      end
    end

    it_behaves_like :json_api_admin_check_authorization

    context 'with filter by q850_mode_id' do
      subject do
        get json_api_request_path, params: { filter: { 'q850-mode-id-eq': System::Q850::MODE_GENERATE } }, headers: json_api_request_headers
      end

      let!(:disconnect_policy) { create(:disconnect_policy, q850_mode_id: System::Q850::MODE_GENERATE) }

      before { create(:disconnect_policy, q850_mode_id: System::Q850::MODE_DISABLED) }

      it 'responds with filtered records' do
        subject
        expect(response_json[:data].pluck(:id)).to contain_exactly(disconnect_policy.id.to_s)
      end
    end
  end

  describe 'GET /api/rest/admin/disconnect-policies/{id}' do
    subject do
      get json_api_request_path, params: nil, headers: json_api_request_headers
    end

    let(:json_api_request_path) { "#{super()}/#{disconnect_policy.id}" }
    let!(:disconnect_policy) { create(:disconnect_policy, q850_mode_id: System::Q850::MODE_RELAY) }

    it 'responds with correct data' do
      subject
      expect(response_json[:data]).to have_jsonapi_id(disconnect_policy.id)
      expect(response_json[:data]).to have_jsonapi_attributes(
                                        name: disconnect_policy.name,
                                        'q850-mode-id': System::Q850::MODE_RELAY
                                      )
    end

    it_behaves_like :json_api_admin_check_authorization
  end

  describe 'POST /api/rest/admin/disconnect-policies' do
    subject do
      post json_api_request_path, params: request_body.to_json, headers: json_api_request_headers
    end

    let(:request_body) { { data: { type: json_api_resource_type, attributes: json_api_request_attributes } } }
    let(:json_api_request_attributes) { { name: 'test policy' } }
    let(:disconnect_policy) { DisconnectPolicy.last! }

    it_behaves_like :json_api_admin_check_authorization, status: 201

    context 'with only required fields' do
      it 'creates disconnect policy with global Q.850 mode' do
        expect { subject }.to change { DisconnectPolicy.count }.by(1)
        expect(disconnect_policy).to have_attributes(name: 'test policy', q850_mode_id: System::Q850::MODE_INHERIT)
      end

      include_examples :responds_with_status, 201
    end

    context 'with q850-mode-id' do
      let(:json_api_request_attributes) { super().merge('q850-mode-id': System::Q850::MODE_GENERATE) }

      it 'creates disconnect policy' do
        expect { subject }.to change { DisconnectPolicy.count }.by(1)
        expect(disconnect_policy).to have_attributes(name: 'test policy', q850_mode_id: System::Q850::MODE_GENERATE)
      end

      include_examples :responds_with_status, 201
    end

    context 'with invalid q850-mode-id' do
      let(:json_api_request_attributes) { super().merge('q850-mode-id': 4) }

      include_examples :returns_json_api_errors, errors: {
        detail: 'q850-mode-id - is not included in the list'
      }
    end
  end

  describe 'PATCH /api/rest/admin/disconnect-policies/{id}' do
    subject do
      patch json_api_request_path, params: request_body.to_json, headers: json_api_request_headers
    end

    let(:json_api_request_path) { "#{super()}/#{disconnect_policy.id}" }
    let!(:disconnect_policy) { create(:disconnect_policy) }
    let(:request_body) do
      {
        data: {
          id: disconnect_policy.id.to_s,
          type: json_api_resource_type,
          attributes: { 'q850-mode-id': System::Q850::MODE_DISABLED }
        }
      }
    end

    it 'updates disconnect policy' do
      expect { subject }.to change { disconnect_policy.reload.q850_mode_id }
        .from(System::Q850::MODE_INHERIT).to(System::Q850::MODE_DISABLED)
    end

    include_examples :responds_with_status, 200
  end
end
