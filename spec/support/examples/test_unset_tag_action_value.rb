# frozen_string_literal: true

RSpec.shared_examples :test_unset_tag_action_value do |factory: nil, controller_name:|
  let(:tag) do
    create(:routing_tag, :ua)
  end

  let(:record) do
    create(factory, tag_action_value: [tag.id])
  end

  subject do
    visit "/#{controller_name}/#{record.id}/edit"

    form = PageObjects::GenericFormPage.new.form
    within(form.field(:tag_action_value).root_element) do
      page.unselect tag.name
    end
    form.submit
  end

  it 'saves empyt array' do
    subject
    expect(page).to have_current_path("/#{controller_name}/#{record.id}")
    expect(record.reload.tag_action_value).to be_empty
  end
end
