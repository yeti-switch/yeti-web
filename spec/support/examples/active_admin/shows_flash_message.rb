# frozen_string_literal: true

RSpec.shared_examples :shows_flash_message do |type, text|
  it "shows flash #{type}" do
    subject
    expect(PageObjects::GenericPage.new.flashes).to have_flash(type, text)
  end
end
