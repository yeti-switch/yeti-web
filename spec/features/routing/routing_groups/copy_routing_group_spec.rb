# frozen_string_literal: true

RSpec.describe 'Copy Routing group action', type: :feature do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RoutingGroupsFormPage.new }

  context 'success' do
    let!(:routing_group) do
      create(:routing_group).reload # after_save
    end

    let(:new_name) { routing_group.name + '_copy' }

    before { visit routing_routing_group_path(routing_group.id) }

    before do
      click_link('Copy', exact_text: true)
      form_page.form.field(:name).fill(new_name)
    end

    subject do
      form_page.form.submit
      expect(page).to have_selector(:active_admin_panel, /Routing Group Details\z/) # wait page reload
    end

    it 'creates new Routing group with identical fields, except name' do
      expect { subject }.to change { Routing::RoutingGroup.count }.by(1)
      expect(routing_group.dialpeers.count).to eq(0)
      expect(Routing::RoutingGroup.last).to have_attributes(
        name: new_name
      )
    end
  end
end
