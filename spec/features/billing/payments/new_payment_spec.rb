# frozen_string_literal: true

RSpec.describe 'Create new Payment', type: :feature, js: true do
  subject do
    visit new_payment_path
    fill_in_form!
    submit_form!
  end

  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::PaymentsFormPage.new }
  let!(:account) { create(:account) }

  let(:submit_form!) do
    click_button 'Create Payment'
  end
  let(:fill_in_form!) do
    fill_in_tom_select('Account', with: account.display_name, search: true)
    fill_in 'Amount', with: 100_500
    fill_in 'Notes', with: 'Some notes'
    fill_in 'Private notes', with: 'Some private notes'
  end

  it 'creates new payment successfully' do
    expect {
      subject
      expect(form_page.flashes).to have_flash(:notice, 'Payment was successfully created.')
    }.to change { Payment.count }.by(1)
                                 .and change { account.reload.balance }.by(100_500)

    payment = Payment.last!
    expect(page).to have_current_path payment_path(payment.id)
    expect(payment).to have_attributes(
      type_id: Payment::CONST::TYPE_ID_MANUAL,
      status_id: Payment::CONST::STATUS_ID_COMPLETED,
      account: account,
      currency_id: account.currency_id,
      amount: 100_500,
      notes: 'Some notes',
      private_notes: 'Some private notes'
    )
  end

  context 'without Amount' do
    let(:fill_in_form!) do
      fill_in_tom_select('Account', with: account.display_name, search: true)
      fill_in 'Notes', with: 'Some notes'
      fill_in 'Private notes', with: 'Some private notes'
    end

    it 'does not create payment' do
      expect {
        subject
        expect(form_page.form).to have_exact_semantic_errors("Amount can't be blank")
      }.to change { Payment.count }.by(0)
                                   .and change { account.reload.balance }.by(0)

      expect(page).to have_current_path payments_path
      expect(page).to have_field_tom_select('Account', with: account.display_name)
    end
  end

  context 'with Amount 0' do
    let(:fill_in_form!) do
      fill_in_tom_select('Account', with: account.display_name, search: true)
      fill_in 'Amount', with: 0
      fill_in 'Notes', with: 'Some notes'
      fill_in 'Private notes', with: 'Some private notes'
    end

    it 'does not create payment' do
      expect {
        subject
        expect(form_page.form).to have_exact_semantic_errors('Amount must be other than 0')
      }.to change { Payment.count }.by(0)
                                   .and change { account.reload.balance }.by(0)

      expect(page).to have_current_path payments_path
      expect(page).to have_field_tom_select('Account', with: account.display_name)
    end
  end
end
