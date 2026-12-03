# frozen_string_literal: true

RSpec.describe 'Create Dialpeer Imports' do
  subject do
    visit dialpeers_path
    index_page.action_items.click('Import Dialpeers')
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::DialpeersIndexPage.new }
  let(:imports_index_page) { ActiveAdminPages::DialpeerImportsIndexPage.new }
  let!(:routing_group) { create(:routing_group) }
  let!(:contractor) { create(:vendor) }
  let!(:gateway) { create(:gateway, contractor: contractor) }
  let!(:dialpeer) { create(:dialpeer, dialpeer_attrs) }
  let!(:dialpeer_attrs) do
    {
      prefix: '123456',
      src_rewrite_rule: '4587',
      dst_rewrite_rule: '789',
      gateway: gateway,
      routing_group: routing_group,
      src_rewrite_result: '1145',
      dst_rewrite_result: '86554',
      vendor: contractor
    }
  end

  it 'has correct import form', js: true do
    subject

    expect(page).to have_field 'Col sep*', with: ',', exact: true
    expect(page).to have_field 'Row sep*', with: '', exact: true
    expect(page).to have_field 'Quote char*', with: '', exact: true

    expect(page).to have_field 'File', type: :file
    expect(page).to have_field 'Script', with: '', exact: true
  end

  context 'when dialpeer imports already exists' do
    let!(:import) { create(:importing_dialpeer, o_id: dialpeer.id) }

    it 'redirects to imports page' do
      subject
      expect(imports_index_page.flashes).to have_flash(:notice, 'Please finish your previous import session.')
      expect(page).to have_current_path dialpeer_imports_path
      expect(imports_index_page.table).to have_rows(count: 1)
    end
  end

  context 'apply unique columns', js: true do
    let!(:gateway_group) { create(:gateway_group, vendor: contractor) }
    let!(:dialpeer_1) { create(:dialpeer, dialpeer_1_attrs) }
    let(:dialpeer_1_attrs) do
      {
        prefix: '1',
        gateway: gateway,
        gateway_group: nil,

        src_rewrite_rule: '4587',
        dst_rewrite_rule: '789',
        routing_group: routing_group,
        src_rewrite_result: '1145',
        dst_rewrite_result: '86554',
        vendor: contractor
      }
    end
    let!(:dialpeer_2) { create(:dialpeer, dialpeer_2_attrs) }
    let(:dialpeer_2_attrs) do
      {
        prefix: '123',
        gateway: nil,
        gateway_group: gateway_group,

        src_rewrite_rule: '4587',
        dst_rewrite_rule: '789',
        routing_group: routing_group,
        src_rewrite_result: '1145',
        dst_rewrite_result: '86554',
        vendor: contractor
      }
    end
    let!(:import_1) { create(:importing_dialpeer, o_id: nil, prefix: 1, gateway_id: gateway.id, gateway_group: nil) }
    let!(:import_2) { create(:importing_dialpeer, o_id: nil, prefix: 123, gateway_id: nil, gateway_group_id: gateway_group.id) }
    let!(:import_3) { create(:importing_dialpeer, o_id: nil, prefix: 123, gateway_id: 2, gateway_group: nil) }
    let!(:import_4) { create(:importing_dialpeer, o_id: nil, prefix: 123, gateway_id: 3, gateway_group: nil) }

    subject do
      super()
      imports_index_page.batch_actions.select_all
      click_on 'Apply unique columns'
      fill_in_form!
      click_on 'OK'
    end

    let(:fill_in_form!) do
      fill_in_tom_select 'Unique Columns', with: %w[prefix gateway_id gateway_group_id], search: true
      # fill_in_tom_select 'Unique Columns', with: 'prefix', search: true
      #       fill_in_tom_select 'Unique Columns', with: 'gateway_id', search: true
      #       fill_in_tom_select 'Unique Columns', with: 'gateway_group_id', search: true
    end

    it 'should fill correct o_id for imported data' do
      subject
      expect(import_1.reload.o_id).to eq dialpeer_1.id
      expect(import_2.reload.o_id).to eq dialpeer_2.id
    end

    context 'with additional_filter' do
      let(:fill_in_form!) do
        super()
        fill_in 'Additional SQL filter', with: "tb.id=#{dialpeer_1.id}"
      end

      it 'changes only filtered record' do
        subject
        expect(import_1.reload.o_id).to eq dialpeer_1.id
        expect(import_2.reload.o_id).to eq nil
      end
    end
  end
end
