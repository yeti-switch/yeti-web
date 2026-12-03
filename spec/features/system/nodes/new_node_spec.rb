# frozen_string_literal: true

RSpec.describe 'Create new Node', type: :feature do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::NodesFormPage.new }

  let(:attributes) do
    {
      id: 1,
      name: 'test Node',
      pop: @pop.display_name,
      rpc_endpoint: '10.10.10.10:7080'
    }
  end

  before do
    @pop = create(:pop)
    visit new_node_path

    attributes.each do |key, value|
      form_page.form.field(key).fill(value)
    end
  end

  it 'creates new Node succesfully' do
    form_page.form.submit

    expect(form_page.flashes).to have_flash(:notice, 'Node was successfully created.')

    expect(Node.last).to have_attributes(
      id: attributes[:id],
      name: attributes[:name],
      pop_id: @pop.id,
      rpc_endpoint: attributes[:rpc_endpoint]
    )
  end
end
