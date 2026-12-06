# frozen_string_literal: true

ActiveAdmin.register Equipment::Registration do
  menu parent: 'Equipment', priority: 81, label: 'Registrations'
  config.batch_actions = true

  includes :pop, :node, :transport_protocol

  acts_as_audit

  acts_as_export :id, :name, :enabled,
                 [:pop_name, proc { |row| row.pop.try(:name) }],
                 [:node_name, proc { |row| row.node.try(:name) }],
                 [:transport_protocol_name, proc { |row| row.transport_protocol.try(:name) }],
                 :sip_schema_name,
                 :sip_interface_name,
                 :domain,
                 :username,
                 :display_username,
                 :auth_user,
                 :auth_realm,
                 :route_set,
                 :contact,
                 :expire,
                 :force_expire,
                 :retry_delay,
                 :max_attempts

  acts_as_import resource_class: Importing::Registration
  acts_as_clone
  acts_as_safe_destroy
  acts_as_status

  permit_params :name, :enabled, :pop_id, :node_id, :domain, :username, :display_username,
                :auth_user, :auth_realm, :route_set, :contact,
                :auth_password,
                :expire, :force_expire,
                :retry_delay, :max_attempts, :transport_protocol_id, :sip_schema_id,
                :sip_interface_name

  index do
    selectable_column
    id_column
    actions
    column :name
    column :enabled
    column :pop
    column :node
    column :sip_schema_id, &:sip_schema_name
    column 'SIP Interface Name', :sip_interface_name, sortable: :sip_interface_name
    column :transport_protocol
    column :domain
    column :username
    column :display_username
    column :auth_user
    column :auth_realm
    column :route_set
    column :contact
    column :expire
    column :force_expire
    column :retry_delay
    column :max_attempts
  end

  filter :id, label: 'ID'
  filter :name
  boolean_filter :enabled
  filter :pop, input_html: { class: 'tom-select' }
  filter :node, input_html: { class: 'tom-select' }
  filter :sip_schema_id, as: :select, collection: proc { Equipment::Registration::SIP_SCHEMAS.invert }, input_html: { class: 'tom-select' }
  filter :sip_interface_name, label: 'SIP Interface Name'
  filter :transport_protocol, input_html: { class: 'tom-select' }, collection: proc { Equipment::TransportProtocol.pluck(:name, :id) }
  filter :domain
  filter :username
  filter :auth_user
  filter :auth_password
  filter :auth_realm
  filter :contact

  form do |f|
    f.semantic_errors *f.object.errors.attribute_names
    f.inputs form_title do
      f.input :name
      f.input :enabled
      f.input :pop, as: :select,
                    include_blank: 'Any',
                    input_html: { class: 'tom-select' }
      f.input :node, as: :select,
                     include_blank: 'Any',
                     input_html: { class: 'tom-select' }
      f.input :sip_schema_id, as: :select, include_blank: false, collection: Equipment::Registration::SIP_SCHEMAS.invert, input_html: { class: 'tom-select' }
      f.input :sip_interface_name, label: 'SIP Interface Name'
      f.input :transport_protocol, as: :select, include_blank: false, input_html: { class: 'tom-select' }
      f.input :domain
      f.input :username
      f.input :display_username
      f.input :auth_user
      if authorized?(:allow_auth_credentials)
        f.input :auth_password, as: :string
      end
      f.input :auth_realm, hint: 'Leave empty to accept any realm'

      f.input :route_set, as: :newline_array_of_headers

      f.input :contact
      f.input :expire
      f.input :force_expire
      f.input :retry_delay
      f.input :max_attempts
    end
    f.actions
  end

  show do |_s|
    attributes_table do
      row :id
      row :name
      row :enabled
      row :pop
      row :node
      row :sip_schema_id, &:sip_schema_name
      row :sip_interface_name
      row :transport_protocol
      row :domain
      row :username
      row :display_username
      row :auth_user
      if authorized?(:allow_auth_credentials)
        row :auth_password
      end
      row :auth_realm
      row :route_set
      row :contact
      row :expire
      row :force_expire
      row :retry_delay
      row :max_attempts
    end
  end
end
