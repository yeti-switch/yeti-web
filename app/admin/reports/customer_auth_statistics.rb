# frozen_string_literal: true

ActiveAdmin.register Stats::CustomerAuthStats, as: 'Customer Auth Statistic' do
  config.batch_actions = false # no destroy action, so the default batch Delete is hidden
  actions :index
  menu parent: 'Reports', label: 'Customer Auth Statistic', priority: 105

  controller do
    def scoped_collection
      super.preload(:customer_auth)
    end
  end

  filter :calls_count
  filter :customer_duration
  filter :customer_price
  filter :customer_price_no_vat
  filter :duration
  filter :timestamp, as: :date_time_range
  filter :vendor_price
  association_ajax_filter :customer_auth_id_eq,
                          label: 'Customer Auth',
                          scope: -> { CustomersAuth.order(:name) },
                          path: '/customers_auths/search'

  index do
    id_column

    column :timestamp
    column 'Customer Auth' do |r|
      r.customer_auth ? auto_link(r.customer_auth) : r.customer_auth_id
    end
    column :calls_count
    column :customer_duration
    column :customer_price
    column :customer_price_no_vat
    column :duration
    column :vendor_price
  end
end
