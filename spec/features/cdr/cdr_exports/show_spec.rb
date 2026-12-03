# frozen_string_literal: true

RSpec.describe 'CDR export show page' do
  include_context :login_as_admin
  let(:show_page) { ActiveAdminPages::CdrExportsShowPage.new }

  context 'when valid data' do
    let!(:record) { create(:cdr_export, :completed) }

    before { visit cdr_export_path(record) }

    it 'should render show page properly' do
      expect(show_page).to have_page_title(text: record.decorate.display_name)
      expect(page).to have_selector(:active_admin_sidebar, 'History')
      expect(show_page).to have_action_item('History')
    end
  end
end
