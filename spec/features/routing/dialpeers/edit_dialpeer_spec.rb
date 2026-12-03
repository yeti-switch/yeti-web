# frozen_string_literal: true

RSpec.describe 'Edit Dialpeer', js: true do
  subject do
    visit edit_dialpeer_path(record.id)
    fill_form!
    submit_form!
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::DialpeersFormPage.new }
  let(:submit_form!) do
    click_button 'Update Dialpeer'
  end

  let!(:routing_tags) do
    FactoryBot.create_list(:routing_tag, 5)
  end
  let!(:record) do
    FactoryBot.create(:dialpeer)
  end

  context 'when nothing changed' do
    let(:fill_form!) { nil }
    let!(:record) do
      FactoryBot.create(
        :dialpeer,
        routing_tag_ids: [routing_tags[0].id, nil],
        # empty string applied by default when dialpeer created from admin UI
        dst_rewrite_result: '',
        dst_rewrite_rule: '',
        src_name_rewrite_result: '',
        src_name_rewrite_rule: '',
        src_rewrite_result: '',
        src_rewrite_rule: '',
        # timestamps cropped to minutes when dialpeer created from admin UI
        valid_from: 2.days.ago.change(sec: 0),
        valid_till: 1.day.ago.change(sec: 0)
      )
    end

    it 'does not change attributes' do
      expect {
        subject
        expect(form_page.flashes).to have_flash(:notice, 'Dialpeer was successfully updated.')
      }.not_to change {
        record.reload.attributes
      }
    end
  end

  context 'with rates change' do
    let(:fill_form!) do
      fill_in 'Initial rate', with: '0.31'
      fill_in 'Next rate', with: '0.72'
    end

    it 'changes rates' do
      subject
      expect(form_page.flashes).to have_flash(:notice, 'Dialpeer was successfully updated.')
      expect(record.reload).to have_attributes(
                                 initial_rate: 0.31,
                                 next_rate: 0.72
                               )
    end
  end

  context 'with empty routing tags' do
    let!(:record) do
      FactoryBot.create(:dialpeer, routing_tag_ids: [routing_tags[2].id, nil])
    end
    let(:fill_form!) do
      tom_select_deselect_values 'Routing tags', values: [routing_tags[2].name, Routing::RoutingTag::ANY_TAG]
    end

    it 'changes routing tags' do
      subject
      expect(form_page.flashes).to have_flash(:notice, 'Dialpeer was successfully updated.')
      expect(record.reload).to have_attributes(
                                 routing_tag_ids: []
                               )
    end
  end

  context 'with only any tag routing tag' do
    let(:fill_form!) do
      fill_in_tom_select 'Routing tags', with: Routing::RoutingTag::ANY_TAG, multiple: true
    end

    it 'changes routing tags to contain nil' do
      subject
      expect(form_page.flashes).to have_flash(:notice, 'Dialpeer was successfully updated.')
      expect(record.reload).to have_attributes(
                                 routing_tag_ids: [nil]
                               )
    end
  end

  context 'with filled routing tags' do
    let(:fill_form!) do
      fill_in_tom_select 'Routing tags', with: [
        Routing::RoutingTag::ANY_TAG,
        routing_tags[3].name,
        routing_tags[1].name,
        routing_tags[2].name
      ]
    end

    it 'changes routing tags' do
      subject
      expect(form_page.flashes).to have_flash(:notice, 'Dialpeer was successfully updated.')
      expect(record.reload).to have_attributes(
                                 routing_tag_ids: [
                                   routing_tags[1].id,
                                   routing_tags[2].id,
                                   routing_tags[3].id,
                                   nil
                                 ]
                               )
    end
  end

  context 'with different vendor and account' do
    let!(:old_vendor) { FactoryBot.create(:vendor) }
    let!(:old_account) { FactoryBot.create(:account, contractor: old_vendor) }
    let!(:old_gateway) { FactoryBot.create(:gateway, contractor: old_vendor) }
    let!(:old_gateway_group) { FactoryBot.create(:gateway_group, vendor: old_vendor) }
    let!(:record) do
      FactoryBot.create(:dialpeer, record_attrs)
    end
    let(:record_attrs) do
      {
        vendor: old_vendor,
        account: old_account,
        gateway: old_gateway
      }
    end
    let!(:vendor) { FactoryBot.create(:vendor) }
    let!(:account) { FactoryBot.create(:account, contractor: vendor) }
    let(:fill_form!) do
      fill_in_tom_select 'Vendor', with: vendor.name, search: true
      select_tom_select_by_value 'Account', { account.id => account.name }
    end

    it 'does not update dialpeer' do
      subject
      expect(form_page.form).to have_exact_semantic_errors('Specify a gateway_group or a gateway')
    end

    context 'when gateway_group was filled' do
      let(:record_attrs) do
        super().merge gateway: nil, gateway_group: old_gateway_group
      end

      it 'does not update dialpeer' do
        subject
        expect(form_page.form).to have_exact_semantic_errors('Specify a gateway_group or a gateway')
      end
    end

    context 'when dialpeer linked to shared gateway' do
      let(:old_gateway) { FactoryBot.create(:gateway, contractor: old_vendor, is_shared: true) }

      it 'updates correctly' do
        subject
        expect(form_page.flashes).to have_flash(:notice, 'Dialpeer was successfully updated.')
        expect(record.reload).to have_attributes(
                                   vendor: vendor,
                                   account: account,
                                   gateway: old_gateway,
                                   gateway_group: nil
                                 )
      end
    end

    context 'when new vendor has gateway' do
      let!(:gateway) { FactoryBot.create(:gateway, contractor: vendor) }

      it 'does not update dialpeer' do
        subject
        expect(form_page.form).to have_exact_semantic_errors('Specify a gateway_group or a gateway')
      end

      context 'with gateway' do
        let(:fill_form!) do
          super()
          select_tom_select_by_value 'Gateway', { gateway.id => gateway.name }, exact_label: true
        end

        it 'updates correctly' do
          subject
          expect(form_page.flashes).to have_flash(:notice, 'Dialpeer was successfully updated.')
          expect(record.reload).to have_attributes(
                                     vendor: vendor,
                                     account: account,
                                     gateway: gateway,
                                     gateway_group: nil
                                   )
        end
      end
    end

    context 'when new vendor has gateway_group' do
      let(:record_attrs) do
        super().merge gateway: nil, gateway_group: old_gateway_group
      end
      let!(:gateway_group) { FactoryBot.create(:gateway_group, vendor: vendor) }

      it 'does not update dialpeer' do
        subject
        expect(form_page.form).to have_exact_semantic_errors('Specify a gateway_group or a gateway')
      end

      context 'with gateway_group' do
        let(:fill_form!) do
          super()
          select_tom_select_by_value 'Gateway Group', { gateway_group.id => gateway_group.name }
        end

        it 'updates correctly' do
          subject
          expect(form_page.flashes).to have_flash(:notice, 'Dialpeer was successfully updated.')
          expect(record.reload).to have_attributes(
                                     vendor: vendor,
                                     account: account,
                                     gateway: nil,
                                     gateway_group: gateway_group
                                   )
        end
      end
    end
  end
end
