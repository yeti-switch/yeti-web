# frozen_string_literal: true

RSpec.describe AdminUser, '#destroy' do
  subject { admin_user.destroy! }

  let!(:admin_user) { create(:admin_user, email: 'first@example.com') }

  context 'without contacts' do
    before { admin_user.billing_contact.destroy! }

    it 'deletes admin user' do
      expect { subject }.to change { described_class.where(id: admin_user.id).count }.from(1).to(0)
    end
  end

  context 'with one contact' do
    it 'deletes admin user and its contact' do
      contact_id = admin_user.billing_contact.id

      subject

      expect(described_class.where(id: admin_user.id)).to be_empty
      expect(Billing::Contact.where(id: contact_id)).to be_empty
    end
  end

  context 'with several contacts' do
    let!(:extra_contacts) { create_list(:contact, 2, contractor: nil, admin_user: admin_user) }
    let(:event_subscription) do
      System::EventSubscription.find_by!(event: System::EventSubscription::CONST::EVENT_ACCOUNT_LOW_THRESHOLD_REACHED)
    end
    let(:other_contact) { create(:contact) }

    before do
      event_subscription.update!(send_to: [*extra_contacts.map(&:id), other_contact.id])
    end

    it 'deletes admin user and all its contacts' do
      contact_ids = [admin_user.billing_contact.id, *extra_contacts.map(&:id)]

      subject

      expect(described_class.where(id: admin_user.id)).to be_empty
      expect(Billing::Contact.where(id: contact_ids)).to be_empty
    end

    it 'removes deleted contacts from event subscriptions' do
      subject

      expect(event_subscription.reload.send_to).to eq([other_contact.id])
    end
  end

  context 'with contact that also belongs to contractor' do
    let!(:contractor_contact) { create(:contact, admin_user: admin_user) }

    it 'keeps the contact without admin user' do
      subject

      expect(contractor_contact.reload).to have_attributes(
                                             admin_user_id: nil,
                                             contractor_id: contractor_contact.contractor_id
                                           )
    end
  end
end

RSpec.describe AdminUser, '#email' do
  it 'returns email of the contact with the lowest id' do
    admin_user = create(:admin_user, email: 'first@example.com')
    create(:contact, contractor: nil, admin_user: admin_user, email: 'second@example.com')

    expect(described_class.find(admin_user.id).email).to eq('first@example.com')
  end
end
