# frozen_string_literal: true

RSpec.describe 'Create new CDR export', js: true do
  subject do
    visit new_cdr_export_path
    fill_form!
    form_page.form.submit
  end

  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::CdrExportsFormPage.new }
  let!(:customer) { create(:customer) }
  let!(:account) do
    create(:account, name: 'rspec', contractor: customer)
  end

  context 'multi-number filter hints' do
    let(:fill_form!) { nil }

    it 'renders localized formtastic hints for the number list filters' do
      visit new_cdr_export_path

      expect(page).to have_text(
        'List of Source Numbers separated by comma or new line. ' \
        'Matches CDRs whose value equals any of the listed numbers.'
      )
      expect(page).to have_text(
        'List of Destination Numbers separated by comma or new line. ' \
        'Matches CDRs whose value equals any of the listed numbers.'
      )
    end
  end

  context 'with all filled attributes' do
    let(:fill_form!) do
      fill_in_tom_select 'Fields', with: %w[success id], exact: true
      fill_in_tom_select 'Customer acc id eq', with: account.name, search: true
      fill_in 'Time start gteq', with: '2018-01-01'
      fill_in 'Time start lteq', with: '2018-03-01'
    end

    it 'cdr export should be created' do
      subject
      expect(form_page.flashes).to have_flash(:notice, 'Cdr export was successfully created.')

      cdr_export = CdrExport.last!
      expect(page).to have_current_path cdr_export_path(cdr_export)

      expect(cdr_export).to have_attributes(
        callback_url: '',
        fields: %w[success id],
        status: 'Pending',
        time_zone_name: 'UTC',
        filters: a_kind_of(CdrExport::FiltersModel)
      )
      expect(cdr_export.filters_json).to match(
        time_start_gteq: '2018-01-01T00:00:00.000Z',
        time_start_lteq: '2018-03-01T00:00:00.000Z',
        customer_acc_id_eq: account.id
      )
    end
  end

  context 'with inherited fields' do
    let!(:cdr_export) { FactoryBot.create(:cdr_export, :completed, fields:) }
    let(:fields) { %w[id customer_id success] }

    let(:fill_form!) do
      fill_in_tom_select 'Customer acc id eq', with: account.name, search: true
      fill_in 'Time start gteq', with: '2018-01-01'
      fill_in 'Time start lteq', with: '2018-03-01'
    end

    it 'cdr export should be created' do
      subject
      expect(page).to have_text('Cdr export was successfully created.')

      cdr_export = CdrExport.last!
      expect(page).to have_current_path cdr_export_path(cdr_export)

      expect(cdr_export).to have_attributes(
        callback_url: '',
        fields: %w[id customer_id success],
        status: 'Pending',
        filters: a_kind_of(CdrExport::FiltersModel)
      )
      expect(cdr_export.filters_json).to match(
        time_start_gteq: '2018-01-01T00:00:00.000Z',
        time_start_lteq: '2018-03-01T00:00:00.000Z',
        customer_acc_id_eq: account.id
      )
    end

    context 'when fields have a certain order' do
      let(:fields) { %w[customer_id id success] }

      it 'CDR Export should be created with correct fields order' do
        subject
        expect(page).to have_text('Cdr export was successfully created.')
        expect(CdrExport.last!).to have_attributes(
          callback_url: '',
          fields: %w[customer_id id success],
          status: 'Pending',
          filters: a_kind_of(CdrExport::FiltersModel)
        )
      end
    end
  end

  context 'with all filled filters' do
    let(:countries) { System::Country.all }
    let!(:vendor) { create(:vendor) }
    let!(:vendor_acc) { create(:account, name: 'test', contractor: vendor) }
    let!(:customer_auth) { create(:customers_auth, external_type: 'term') }
    let!(:gateway1) { create(:gateway) }
    let!(:gateway2) { create(:gateway) }

    let(:fill_form!) do
      within(form_page.form.root_element) do
        fill_in_tom_select 'Fields', with: 'success', multiple: true
        fill_in_tom_select 'Fields', with: 'id', multiple: true, exact: true

        # filters
        fill_in 'Customer external id eq', with: '1231'
        fill_in_tom_select 'Customer id eq', with: "#{customer.name} | #{customer.id}", search: customer.name
        fill_in 'Customer acc external id eq', with: '1232'
        fill_in_tom_select 'Customer acc id eq', with: account.display_name, search: account.name
        fill_in 'Vendor external id eq', with: '1233'
        fill_in_tom_select 'Vendor id eq', with: "#{vendor.name} | #{vendor.id}", search: vendor.name
        fill_in 'Vendor acc external id eq', with: '1234'
        fill_in_tom_select 'Vendor acc id eq', with: vendor_acc.display_name, search: vendor_acc.name
        fill_in 'Customer auth external id eq', with: customer_auth.external_id.to_s
        fill_in_tom_select 'Customer auth id eq', with: "#{customer_auth.name} | #{customer_auth.id}"
        fill_in 'Src prefix in contains', with: 'src_prefix_in_test'
        fill_in 'Src prefix routing contains', with: 'src_prefix_routing_test'
        fill_in 'Src prefix out contains', with: 'src_prefix_out_test'
        fill_in 'Src prefix in', with: '111, 222', exact: true
        fill_in 'Src prefix routing', with: '333', exact: true
        fill_in 'Src prefix out', with: '444, 555', exact: true
        fill_in 'Dst prefix in contains', with: 'dst_prefix_in_test'
        fill_in 'Dst prefix in', with: '666, 777', exact: true
        fill_in 'Dst prefix routing contains', with: 'dst_prefix_routing_test'
        fill_in 'Dst prefix routing', with: '888', exact: true
        fill_in 'Dst prefix out contains', with: 'dst_prefix_out_test'
        fill_in 'Dst prefix out', with: '999, 1010', exact: true
        fill_in_tom_select 'Src country id eq', with: countries.first.name
        fill_in_tom_select 'Dst country id eq', with: countries.last.name
        fill_in 'Routing tag ids include', with: 2
        fill_in 'Routing tag ids exclude', with: 25
        fill_in_tom_select 'Routing tag ids empty', with: 'No'
        fill_in_tom_select 'Success eq', with: 'Yes'
        fill_in 'Duration eq', with: '30'
        fill_in 'Duration gteq', with: '0'
        fill_in 'Duration lteq', with: '60'
        fill_in_tom_select 'Is last cdr eq', with: 'Yes'
        fill_in 'Failed resource type id eq', with: '10'
        fill_in 'Orig gw external id eq', with: '1236'
        fill_in_tom_select 'Orig gw id eq', with: "#{gateway1.name} | #{gateway1.id}"
        fill_in 'Term gw external id eq', with: '1237'
        fill_in_tom_select 'Term gw id eq', with: "#{gateway2.name} | #{gateway2.id}"
        fill_in 'Time start gteq', with: '2018-01-01'
        fill_in 'Time start lteq', with: '2018-03-01'
        fill_in 'Time start lt', with: '2018-03-01', exact: true
        fill_in 'Customer auth external type eq', with: 'term'
        fill_in 'Customer auth external type not eq', with: 'em'
        fill_in_tom_select 'Customer auth external id in', with: customer_auth.name, multiple: true, search: true
        fill_in_tom_select 'Src country iso in', with: countries.first.name, multiple: true
        fill_in_tom_select 'Dst country iso in', with: countries.first.name, multiple: true

        # all allowed filters must be filled in this test, except the ones
        # intentionally not exposed in the admin form (still usable via API).
        filters_without_form_input = %w[
          src_prefix_in_eq src_prefix_routing_eq src_prefix_out_eq
          dst_prefix_in_eq dst_prefix_routing_eq dst_prefix_out_eq
        ]
        (CdrExport::FiltersModel.attribute_types.keys - filters_without_form_input).each do |filter_key|
          field_id = "cdr_export_filters_#{filter_key}"
          field_node = page.find_field(field_id, visible: :all, disabled: :all)
          expect(field_node.value).to(
            be_present,
            -> { "expect #{field_node.tag_name}##{field_id} to be present, but got #{field_node.value.inspect}" }
          )
        end
      end
    end

    it 'should be created' do
      subject
      expect(page).to have_text('Cdr export was successfully created.')

      cdr_export = CdrExport.last!
      expect(page).to have_current_path cdr_export_path(cdr_export)

      expect(cdr_export).to have_attributes(
                              callback_url: '',
                              fields: %w[success id],
                              status: 'Pending',
                              filters: a_kind_of(CdrExport::FiltersModel)
                            )
      expect(cdr_export.filters_json).to match(
                           time_start_gteq: '2018-01-01T00:00:00.000Z',
                           time_start_lteq: '2018-03-01T00:00:00.000Z',
                           time_start_lt: '2018-03-01T00:00:00.000Z',
                           customer_external_id_eq: 1231,
                           customer_id_eq: customer.id,
                           customer_acc_external_id_eq: 1232,
                           customer_acc_id_eq: account.id,
                           vendor_external_id_eq: 1233,
                           vendor_id_eq: vendor.id,
                           vendor_acc_external_id_eq: 1234,
                           vendor_acc_id_eq: vendor_acc.id,
                           customer_auth_external_id_eq: customer_auth.external_id,
                           customer_auth_id_eq: customer_auth.id,
                           src_prefix_in_contains: 'src_prefix_in_test',
                           src_prefix_routing_contains: 'src_prefix_routing_test',
                           src_prefix_out_contains: 'src_prefix_out_test',
                           src_prefix_in_in: %w[111 222],
                           src_prefix_routing_in: %w[333],
                           src_prefix_out_in: %w[444 555],
                           dst_prefix_in_contains: 'dst_prefix_in_test',
                           dst_prefix_in_in: %w[666 777],
                           dst_prefix_routing_contains: 'dst_prefix_routing_test',
                           dst_prefix_routing_in: %w[888],
                           dst_prefix_out_contains: 'dst_prefix_out_test',
                           dst_prefix_out_in: %w[999 1010],
                           src_country_id_eq: countries.first.id,
                           dst_country_id_eq: countries.last.id,
                           routing_tag_ids_include: 2,
                           routing_tag_ids_exclude: 25,
                           routing_tag_ids_empty: false,
                           success_eq: true,
                           is_last_cdr_eq: true,
                           failed_resource_type_id_eq: 10,
                           orig_gw_external_id_eq: 1236,
                           orig_gw_id_eq: gateway1.id,
                           term_gw_external_id_eq: 1237,
                           term_gw_id_eq: gateway2.id,
                           duration_eq: 30,
                           duration_gteq: 0,
                           duration_lteq: 60,
                           customer_auth_external_type_eq: 'term',
                           customer_auth_external_type_not_eq: 'em',
                           customer_auth_external_id_in: [customer_auth.external_id],
                           dst_country_iso_in: [countries.first.iso2],
                           src_country_iso_in: [countries.first.iso2]
                         )
    end
  end

  context 'with only required filters' do
    let(:fill_form!) do
      within(form_page.form.root_element) do
        fill_in_tom_select 'Fields', with: 'id', multiple: true, exact: true
        fill_in 'Time start gteq', with: '2018-01-01'
        fill_in 'Time start lteq', with: '2018-03-01'
      end
    end

    it 'creates correct cdr_export' do
      subject
      expect(page).to have_text('Cdr export was successfully created.')

      cdr_export = CdrExport.last!
      expect(page).to have_current_path cdr_export_path(cdr_export)

      expect(cdr_export).to have_attributes(
                              callback_url: '',
                              fields: %w[id],
                              status: 'Pending',
                              filters: a_kind_of(CdrExport::FiltersModel)
                            )
      expect(cdr_export.filters_json).to match(
        time_start_gteq: '2018-01-01T00:00:00.000Z',
        time_start_lteq: '2018-03-01T00:00:00.000Z'
      )
    end
  end

  context 'with filter time_start_lt' do
    let(:fill_form!) do
      fill_in_tom_select 'Fields', with: 'success', multiple: true
      fill_in_tom_select 'Fields', with: 'id', multiple: true, exact: true
      fill_in 'Time start gteq', with: '2018-01-01'
      fill_in 'Time start lt', with: '2018-03-01', exact: true
    end

    it 'cdr export should be created' do
      subject
      expect(page).to have_text('Cdr export was successfully created.')

      cdr_export = CdrExport.last!
      expect(page).to have_current_path cdr_export_path(cdr_export)

      expect(cdr_export).to have_attributes(
                              callback_url: '',
                              fields: %w[success id],
                              status: 'Pending',
                              filters: a_kind_of(CdrExport::FiltersModel)
                            )
      expect(cdr_export.filters_json).to match(
        time_start_gteq: '2018-01-01T00:00:00.000Z',
        time_start_lt: '2018-03-01T00:00:00.000Z'
      )
    end
  end

  context 'with incorrect filters' do
    let(:fill_form!) do
      fill_in_tom_select 'Fields', with: 'success', multiple: true
      fill_in_tom_select 'Fields', with: 'id', multiple: true, exact: true
    end

    it 'should rise semantic error' do
      subject
      expect(form_page.form).to have_semantic_errors("Filters can't be blank")
      expect(form_page.form.semantic_errors.size).to eq(1)
    end
  end

  context 'when "Customer Auth external ID IN" filter is selected and then form submitted' do
    let!(:customer_auth) { create(:customers_auth, external_type: 'term') }
    let(:fill_form!) { fill_in_tom_select 'Customer auth external id in', with: customer_auth.display_name, multiple: true, search: true }

    it 'should render form with previously selected Customer Auth' do
      subject

      expect(form_page.form).to have_semantic_errors
      expect(form_page.form.semantic_errors.size).to eq(2)
      expect(page).to have_field_tom_select 'Customer auth external id in', with: customer_auth.display_name
    end
  end

  context 'without fields' do
    let(:fill_form!) do
      fill_in 'Time start gteq', with: '2018-01-01'
      fill_in 'Time start lteq', with: '2018-03-01', exact: true
    end

    it 'should rise semantic error' do
      subject
      expect(form_page.form).to have_semantic_errors("Fields can't be blank")
      expect(form_page.form.semantic_errors.size).to eq(1)
    end
  end
end
