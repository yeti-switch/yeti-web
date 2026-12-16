# frozen_string_literal: true

ActiveAdmin.register DisconnectPolicy do
  menu parent: 'Equipment', priority: 80

  acts_as_audit
  acts_as_clone
  acts_as_safe_destroy

  acts_as_export :id, :name
  acts_as_import resource_class: Importing::DisconnectPolicy

  permit_params :name, :q850_mode_id

  index do
    selectable_column
    id_column
    actions
    column :name
    column :q850_mode_id, &:q850_mode_name
  end

  show do |_s|
    attributes_table do
      row :id
      row :name
      row :q850_mode_id, &:q850_mode_name
    end
    active_admin_comments
  end

  form do |f|
    f.semantic_errors *f.object.errors.attribute_names
    f.inputs form_title do
      f.input :name
      f.input :q850_mode_id, as: :select, include_blank: false, collection: System::Q850::POLICY_MODES.invert, input_html: { class: 'tom-select' }
    end
    f.actions
  end

  filter :id
  filter :name
  filter :q850_mode_id, as: :select, collection: proc { System::Q850::POLICY_MODES.invert }, input_html: { class: 'tom-select' }
end
