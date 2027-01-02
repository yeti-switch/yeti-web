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
  end

  describe 'DELETE /api/rest/admin/disconnect-policies/:id' do
    subject do
      delete "#{json_api_request_path}/#{disconnect_policy.id}", params: nil, headers: json_api_request_headers
    end

    let!(:disconnect_policy) { FactoryBot.create(:disconnect_policy) }
    let!(:policy_code) { FactoryBot.create(:disconnect_policy_code, policy: disconnect_policy) }

    it 'destroys policy with its codes' do
      subject
      expect(response).to have_http_status(:no_content)
      expect(DisconnectPolicy).not_to be_exists(disconnect_policy.id)
      expect(DisconnectPolicyCode).not_to be_exists(policy_code.id)
    end

    context 'when policy is used by gateway' do
      before { FactoryBot.create(:gateway, term_disconnect_policy: disconnect_policy) }

      it 'keeps policy and responds with the reason' do
        subject
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('Cannot delete record because dependent term gateways exist')
        expect(DisconnectPolicy).to be_exists(disconnect_policy.id)
        expect(DisconnectPolicyCode).to be_exists(policy_code.id)
      end
    end
  end
end
