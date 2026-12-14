# frozen_string_literal: true

# == Schema Information
#
# Table name: billing.invoice_templates
# Database name: primary
#
#  id                :integer(4)       not null, primary key
#  filename_template :string           default("invoice-{{invoice.reference}}"), not null
#  html_template     :text
#  name              :string           not null
#  created_at        :timestamptz
#
# Unique Constraints
#
#  invoices_templates_name_key  (name)
#
FactoryBot.define do
  factory :invoice_template, class: 'Billing::InvoiceTemplate' do
    sequence(:name) { |n| "invoice_template#{n}" }
    html_template { '<html><body>{{ invoice.reference }}</body></html>' }
  end
end
