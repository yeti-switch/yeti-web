# frozen_string_literal: true

ActiveAdmin.register CdrExport, as: 'CDR Export' do
  config.batch_actions = false # no destroy action, so the default batch Delete is hidden
  menu parent: 'CDR', priority: 97
  actions :index, :show, :create, :new
  decorate_with CdrExportDecorator

  acts_as_clone wrap_resource: lambda { |record|
    record.fields = CdrExport.normalize_fields(record.fields)
    record
  }
  acts_as_audit

  controller do
    include ActionController::Live

    def scoped_collection
      super.preload(:customer_account)
    end

    def build_new_resource
      record = super
      if params[:action] == 'new'
        record.fields = CdrExport.normalize_fields(CdrExport.where(type: CdrExport::TYPE_BASE).last&.fields || [])
        record.time_zone_name ||= CdrExport::DEFAULT_TIME_ZONE_NAME
      end
      record
    end
  end

  filter :id
  filter :status, as: :select, collection: CdrExport::STATUSES, input_html: { class: 'tom-select' }
  filter :rows_count
  account_filter :customer_account, path_params: { q: { contractor_customer_eq: true } }
  filter :callback_url
  filter :created_at
  filter :updated_at
  filter :uuid_equals, label: 'UUID'
  filter :time_zone_name

  action_item(:download, only: [:show]) do
    link_to 'Download', action: :download if resource.completed?
  end

  action_item(:delete_file, only: [:show]) do
    link_to('Delete File', { action: :delete_file }, method: :delete) if resource.completed?
  end

  index do
    selectable_column
    id_column
    column :download do |row|
      link_to 'download', action: :download, id: row.id if row.completed?
    end
    column :status
    column :rows_count
    column :fields
    column :filters do |r|
      r.filters.as_json
    end
    column :customer_account
    column :callback_url
    column :created_at
    column :updated_at
    column :uuid
    actions
  end

  #  id           :integer          not null, primary key
  #  status       :string           not null
  #  fields       :string           default([]), not null, is an Array
  #  filters      :json             not null
  #  callback_url :string
  #  type         :string           not null
  #  created_at   :datetime
  #  updated_at   :datetime
  #  rows_count   :integer
  show do
    columns do
      column do
        attributes_table do
          row :id
          row :status
          row :callback_url
          row :type
          row :customer_account
          row :created_at
          row :updated_at
          row :rows_count
          row 'Time format', &:time_format_with_hint
          row 'Time zone name', &:time_zone_name
        end
        active_admin_comments
      end

      column do
        panel 'Fields' do
          ul do
            resource.fields.each { |field| li field }
          end
        end
        panel 'Filters' do
          present_filter_keys = resource.filters_json.keys
          if present_filter_keys.any?
            attributes_table_for(resource.filters, *present_filter_keys)
          else
            para 'No filters'
          end
        end
      end
    end
  end

  member_action :download do
    Cdr::DownloadCdrExport.call(cdr_export: resource, response_object: response)
  rescue Cdr::DownloadCallRecord::NotFoundError => e
    flash[:error] = e.message
    redirect_back(fallback_location: root_path)
  rescue StandardError => e
    flash[:error] = "An unexpected error occurred: #{e.message}"
    redirect_back(fallback_location: root_path)
  ensure
    response.stream.close
  end

  member_action :delete_file, method: :delete do
    resource.update!(status: CdrExport::STATUS_DELETED)
    flash[:notice] = 'The file will be deleted in background!'
    redirect_back fallback_location: root_path
  end

  permit_params :callback_url,
                :time_format,
                :time_zone_name,
                filters: [
                  :time_start_gteq,
                  :time_start_lteq,
                  :time_start_lt,
                  :customer_id_eq,
                  :customer_external_id_eq,
                  :customer_acc_id_eq,
                  :customer_acc_external_id_eq,
                  :vendor_id_eq,
                  :vendor_external_id_eq,
                  :vendor_acc_id_eq,
                  :vendor_acc_external_id_eq,
                  :is_last_cdr_eq,
                  :success_eq,
                  :customer_auth_id_eq,
                  :customer_auth_external_id_eq,
                  :failed_resource_type_id_eq,
                  :src_prefix_in_contains,
                  :src_prefix_in_eq,
                  :dst_prefix_in_contains,
                  :dst_prefix_in_eq,
                  :src_prefix_routing_contains,
                  :src_prefix_routing_eq,
                  :dst_prefix_routing_contains,
                  :dst_prefix_routing_eq,
                  :src_prefix_out_contains,
                  :src_prefix_out_eq,
                  :dst_prefix_out_contains,
                  :dst_prefix_out_eq,
                  :src_country_id_eq,
                  :dst_country_id_eq,
                  :routing_tag_ids_include,
                  :routing_tag_ids_exclude,
                  :routing_tag_ids_empty,
                  :orig_gw_id_eq,
                  :orig_gw_external_id_eq,
                  :term_gw_id_eq,
                  :term_gw_external_id_eq,
                  :duration_eq,
                  :duration_gteq,
                  :duration_lteq,
                  :customer_auth_external_type_eq,
                  :customer_auth_external_type_not_eq,
                  :src_prefix_in_in,
                  :src_prefix_routing_in,
                  :src_prefix_out_in,
                  :dst_prefix_in_in,
                  :dst_prefix_routing_in,
                  :dst_prefix_out_in,
                  customer_auth_external_id_in: [],
                  dst_country_iso_in: [],
                  src_country_iso_in: []
                ],
                fields: []

  form do |f|
    f.semantic_errors *f.object.errors.attribute_names
    f.inputs do
      f.input :fields,
              as: :select,
              multiple: true,
              collection: CdrExport.fields_collection(f.object.fields),
              input_html: { class: 'tom-select-sortable' },
              required: true

      f.input :callback_url, required: false
    end

    inputs 'Time specific configurations' do
      f.input :time_format, as: :select,
                            collection: CdrExport::ALLOWED_TIME_FORMATS.map { |i| [i.humanize, i] },
                            input_html: { class: 'tom-select' }

      f.input :time_zone_name,
             as: :select,
             include_blank: false,
             input_html: { class: 'tom-select' },
             collection: Yeti::TimeZoneHelper.all | [f.object.time_zone_name.presence].compact
    end
    f.inputs 'Filters', for: [:filters, f.object.filters] do |ff|
      # accounts = Account.order(:name)
      gateways = Gateway.order(:name)
      boolean_options = [['Any', nil], ['Yes', true], ['No', false]]

      ff.input :time_start_gteq, as: :date_time_picker, required: true
      ff.input :time_start_lteq, as: :date_time_picker, required: false
      ff.input :time_start_lt, as: :date_time_picker, required: false

      ff.contractor_input :customer_id_eq,
                          label: 'Customer id eq',
                          path_params: { q: { customer_eq: true } }

      ff.input :customer_external_id_eq, required: false

      ff.account_input :customer_acc_id_eq,
                       label: 'Customer acc id eq',
                       path_params: { q: { contractor_customer_eq: true } }

      ff.input :customer_acc_external_id_eq, required: false

      ff.input :success_eq,
               as: :select,
               collection: boolean_options,
               input_html: { class: 'tom-select' },
               required: false

      ff.input :duration_eq, as: :number
      ff.input :duration_lteq, as: :number
      ff.input :duration_gteq, as: :number

      ff.input :failed_resource_type_id_eq, required: false

      ff.contractor_input :vendor_id_eq,
                          label: 'Vendor id eq',
                          path_params: { q: { vendor_eq: true } }
      ff.input :vendor_external_id_eq, required: false

      ff.account_input :vendor_acc_id_eq,
                       label: 'Vendor acc id eq',
                       path_params: { q: { contractor_vendor_eq: true } }
      ff.input :vendor_acc_external_id_eq, required: false

      ff.input :customer_auth_id_eq,
               as: :select,
               collection: CustomersAuth.order(:name),
               input_html: { class: 'tom-select' },
               required: false
      ff.input :customer_auth_external_id_eq, required: false

      ff.input :is_last_cdr_eq,
               as: :select,
               collection: boolean_options,
               input_html: { class: 'tom-select' },
               required: false

      ff.input :src_prefix_in_contains, required: false
      ff.input :src_prefix_in_in, as: :text, required: false, label: 'Src prefix in',
                                  input_html: { rows: 5, value: ff.object.src_prefix_in_in.presence&.join("\n") }
      ff.input :src_prefix_routing_contains, required: false
      ff.input :src_prefix_routing_in, as: :text, required: false, label: 'Src prefix routing',
                                       input_html: { rows: 5, value: ff.object.src_prefix_routing_in.presence&.join("\n") }
      ff.input :src_prefix_out_contains, required: false
      ff.input :src_prefix_out_in, as: :text, required: false, label: 'Src prefix out',
                                   input_html: { rows: 5, value: ff.object.src_prefix_out_in.presence&.join("\n") }

      ff.input :dst_prefix_in_contains, required: false
      ff.input :dst_prefix_in_in, as: :text, required: false, label: 'Dst prefix in',
                                  input_html: { rows: 5, value: ff.object.dst_prefix_in_in.presence&.join("\n") }
      ff.input :dst_prefix_routing_contains, required: false
      ff.input :dst_prefix_routing_in, as: :text, required: false, label: 'Dst prefix routing',
                                       input_html: { rows: 5, value: ff.object.dst_prefix_routing_in.presence&.join("\n") }
      ff.input :dst_prefix_out_contains, required: false
      ff.input :dst_prefix_out_in, as: :text, required: false, label: 'Dst prefix out',
                                   input_html: { rows: 5, value: ff.object.dst_prefix_out_in.presence&.join("\n") }

      ff.input :src_country_id_eq,
               as: :select,
               collection: System::Country.all,
               input_html: { class: 'tom-select' },
               required: false
      ff.input :dst_country_id_eq,
               as: :select,
               collection: System::Country.all,
               input_html: { class: 'tom-select' },
               required: false

      ff.input :routing_tag_ids_include, required: false
      ff.input :routing_tag_ids_exclude, required: false
      ff.input :routing_tag_ids_empty,
               as: :select,
               collection: boolean_options,
               input_html: { class: 'tom-select' },
               required: false

      ff.input :orig_gw_id_eq,
               as: :select,
               collection: gateways,
               input_html: { class: 'tom-select' },
               required: false
      ff.input :orig_gw_external_id_eq, required: false

      ff.input :term_gw_id_eq,
               as: :select,
               collection: gateways,
               input_html: { class: 'tom-select' },
               required: false
      ff.input :term_gw_external_id_eq, required: false
      ff.input :customer_auth_external_type_eq, required: false
      ff.input :customer_auth_external_type_not_eq, required: false
      ff.input :customer_auth_external_id_in,
               as: :select,
               multiple: true,
               required: false,
               input_html: {
                 class: 'tom-select-ajax',
                 data: {
                   path: '/customers_auths/search_with_return_external_id?q[external_id_null]=false'
                 }
               },
               collection: if ff.object.customer_auth_external_id_in.present?
                             CustomersAuth
                               .where(external_id: ff.object.customer_auth_external_id_in)
                               .order(:name)
                               .map { |r| [r.display_name, r.external_id] }
                           else
                             CustomersAuth.none
                           end
      ff.input :src_country_iso_in,
               as: :select,
               multiple: true,
               collection: System::Country.pluck(:name, :iso2),
               input_html: { class: 'tom-select' },
               required: false
      ff.input :dst_country_iso_in,
               as: :select,
               multiple: true,
               collection: System::Country.pluck(:name, :iso2),
               input_html: { class: 'tom-select' },
               required: false
    end
    f.actions
  end
end
