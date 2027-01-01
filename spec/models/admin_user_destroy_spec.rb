# frozen_string_literal: true

RSpec.describe AdminUser, '#destroy' do
  subject { admin_user.destroy! }

  let!(:admin_user) { create(:admin_user, email: 'first@example.com') }

  context 'without contact' do
    before { admin_user.billing_contact.destroy! }

    it 'deletes admin user' do
      expect { subject }.to change { described_class.where(id: admin_user.id).count }.from(1).to(0)
    end
  end

  context 'with contact' do
    let(:event_subscription) do
      System::EventSubscription.find_by!(event: System::EventSubscription::CONST::EVENT_ACCOUNT_LOW_THRESHOLD_REACHED)
    end
    let(:other_contact) { create(:contact) }

    before do
      event_subscription.update!(send_to: [admin_user.billing_contact.id, other_contact.id])
    end

    it 'deletes admin user and its contact' do
      contact_id = admin_user.billing_contact.id

      subject

      expect(described_class.where(id: admin_user.id)).to be_empty
      expect(Billing::Contact.where(id: contact_id)).to be_empty
    end

    it 'removes deleted contact from event subscriptions' do
      subject

      expect(event_subscription.reload.send_to).to eq([other_contact.id])
    end
  end
end
