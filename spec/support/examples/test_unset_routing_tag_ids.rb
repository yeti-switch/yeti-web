# frozen_string_literal: true

RSpec.shared_examples :test_unset_routing_tag_ids do |factory: nil, controller_name:|
  let(:tag) do
    create(:routing_tag, :ua)
  end

  let(:record) do
    create(factory, routing_tag_ids: [tag.id, nil])
  end

  before do
    visit "/#{controller_name}/#{record.id}/edit"

    form = PageObjects::GenericFormPage.new.form
    within(form.field(:routing_tag_ids).root_element) do
      page.unselect tag.name
      page.unselect Routing::RoutingTag::ANY_TAG
    end
    form.submit
  end

  it 'saves empyt array' do
    expect(page).to have_current_path("/#{controller_name}/#{record.id}")
    expect(record.reload.routing_tag_ids).to be_empty
  end
end
