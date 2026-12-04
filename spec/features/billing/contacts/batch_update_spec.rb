# frozen_string_literal: true

RSpec.describe BatchUpdateForm::Contact, :js do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::ContactsIndexPage.new }
  let!(:_contacts) { FactoryBot.create_list :contact, 3 }
  let!(:contractor) { FactoryBot.create :contractor, vendor: true }
  let!(:admin_user) { FactoryBot.create :admin_user }
  let(:success_message) { I18n.t 'flash.actions.batch_actions.batch_update.job_scheduled' }

  before do
    visit billing_contacts_path
    click_button 'Update batch'
    expect(index_page).to have_modal_dialog
  end

  let(:assign_params) do
    {
      contractor_id: contractor.id.to_s,
      admin_user_id: admin_user.id.to_s,
      email: 'example@gmail.com',
      notes: 'notes'
    }
  end

  let(:fill_batch_form) do
    if assign_params.key? :contractor_id
      check :Contractor_id
      select_by_value assign_params[:contractor_id], from: :contractor_id
    end

    if assign_params.key? :admin_user_id
      check :Admin_user_id
      select_by_value assign_params[:admin_user_id], from: :admin_user_id
    end

    if assign_params.key? :email
      check :Email
      fill_in :email, with: assign_params[:email]
    end

    if assign_params.key? :notes
      check :Notes
      fill_in :notes, with: assign_params[:notes]
    end
  end

  subject do
    fill_batch_form
    click_button 'OK'
    index_page.modal_dialog.confirm
  end

  context 'should check validates' do
    context 'when :email field with wrong format' do
      let(:assign_params) { { email: 'text@text' } }

      it 'should have error: must be matched to the following format' do
        subject
        expect(index_page.flashes).to have_flash(:error, I18n.t('activerecord.errors.models.billing\contact.attributes.email'))
      end
    end

    context 'when all fields is filled with valid values' do
      it 'should have success message' do
        expect do
          subject
          expect(index_page.flashes).to have_flash(:notice, success_message)
        end.to have_enqueued_job(AsyncBatchUpdateJob).on_queue('batch_actions').with 'Billing::Contact', be_present, assign_params, be_present
      end
    end
  end
end
