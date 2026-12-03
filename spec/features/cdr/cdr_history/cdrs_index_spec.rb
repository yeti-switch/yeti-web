# frozen_string_literal: true

RSpec.describe 'CDRs index', type: :feature do
  subject do
    visit cdrs_path
    filter!
  end

  include_context :login_as_admin
  include_context :clean_cdr_db
  include_context :init_routing_tag_collection

  let(:index_page) { ActiveAdminPages::CdrsIndexPage.new }

  before do
    create(:lnp_database, :thinq)
  end

  let!(:routing_tag) { create(:routing_tag) }
  let!(:cdr_no_tags) do
    create :cdr,
           :with_id,
           time_start: 1.hour.ago.utc,
           routing_tag_ids: nil,
           legb_ruri: 'sip:+3809722334455@ims.example.com'
  end

  let!(:cdrs) do
    create_list :cdr, 2,
                :with_id,
                time_start: 1.hour.ago.utc,
                routing_tag_ids: [tag_ua.id, 32_321, tag_us.id]
  end

  let(:filter!) { nil }

  it 'shows CDRs with correct routing tags and masked legb_ruri' do
    subject
    expect(index_page.table).to have_rows(count: 3)

    row = index_page.table.row(cdr_no_tags.id)
    expect(row).to have_cell(:id, exact_text: cdr_no_tags.id.to_s)
    expect(row).to have_cell(:routing_tags, exact_text: '')
    expect(row).to have_cell(:legb_ruri, exact_text: 'sip:+3809722334***@ims.example.com')

    row = index_page.table.row(cdrs.first.id)
    expect(row).to have_cell(:id, exact_text: cdrs.first.id.to_s)
    expect(row.cell(:routing_tags).text.split).to match_array([tag_ua.name, '32321', tag_us.name])
    expect(row).to have_status_tag(:routing_tags, tag_ua.name, type: 'ok')
    expect(row).to have_status_tag(:routing_tags, '32321', type: 'no')
    expect(row).to have_status_tag(:routing_tags, tag_us.name, type: 'ok')

    row = index_page.table.row(cdrs.second.id)
    expect(row).to have_cell(:id, exact_text: cdrs.second.id.to_s)
    expect(row.cell(:routing_tags).text.split).to match_array([tag_ua.name, '32321', tag_us.name])
    expect(row).to have_status_tag(:routing_tags, tag_ua.name, type: 'ok')
    expect(row).to have_status_tag(:routing_tags, '32321', type: 'no')
    expect(row).to have_status_tag(:routing_tags, tag_us.name, type: 'ok')
  end

  context 'with filter by routing tags', js: true do
    let(:filter!) do
      within(index_page.filters.root_element) do
        fill_in_tom_select 'WITH ROUTING TAG', with: routing_tag.name
      end
      index_page.filters.submit
    end

    let!(:cdr_with_one_tag) do
      create(:cdr, routing_tag_ids: [routing_tag.id, tag_ua.id])
    end

    it 'shows one CDR with correct routing tags' do
      subject
      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table.row(cdr_with_one_tag.id)).to have_cell(:id, exact_text: cdr_with_one_tag.id.to_s)
      expect(index_page.table.row(cdr_with_one_tag.id).cell(:routing_tags).text.split).to match_array([routing_tag.name.upcase, tag_ua.name.upcase])
    end
  end

  context 'with filter by customer auth external type', js: true do
    let(:filter!) do
      index_page.filters.filter(:customer_auth_external_type_eq).fill_in(with: 'em')
      index_page.filters.submit
    end

    let!(:cdr) do
      create(:cdr, customer_auth_external_type: 'em')
    end

    it 'shows one CDR with correct routing tags' do
      subject
      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table.row(cdr.id)).to have_cell(:id, exact_text: cdr.id.to_s)
    end
  end

  describe 'Visible columns feature' do
    context 'when click to "Reset" link' do
      subject { click_link :Reset }

      let!(:admin_user) { create :admin_user, visible_columns: { cdrs: %w[id] } }

      before { visit cdrs_path }

      it 'should click to "Reset" link', js: true do
        expect do
          subject
          expect(page).to have_no_link('Reset')
        end.to change { admin_user.reload.visible_columns['cdrs'] }.from(%w[id]).to('')
      end
    end

    context 'when select the several columns and submit form' do
      subject { click_button 'Show' }

      let!(:admin_user) { create :admin_user, visible_columns: { cdrs: %w[id] } }

      before do
        visit cdrs_path
        click_link 'Visible columns'
        select 'time_start', from: 'select_available_columns'
        select 'time_end', from: 'select_available_columns'
      end

      it 'should reload index page and then render only selected columns', js: true do
        expect { subject }.to change { admin_user.reload.visible_columns }.from({ 'cdrs' => %w[id] }).to({ 'cdrs' => %w[id time_start time_end] })
      end
    end
  end
end
