# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Rate Management Projects', bullet: [:n], js: true do
  include_context :login_as_admin

  subject { visit rate_management_projects_path }

  let(:index_page) { ActiveAdminPages::ProjectsIndexPage.new }

  let!(:records) do
    FactoryBot.create_list(:rate_management_project, 3, :filled)
  end

  it 'should render correct table' do
    subject
    expect(index_page.table).to have_rows(count: records.size)
    records.each do |record|
      row = index_page.table.row(record.id)
      expect(row).to have_cell(:id, exact_text: record.id.to_s)
      expect(row).to have_cell(:name, exact_text: record.name)
      expect(row).to have_cell(:routing_group, exact_text: record.routing_group.display_name)
      expect(row).to have_cell(:vendor, exact_text: record.vendor.display_name)
      expect(row).to have_cell(:account, exact_text: record.account.display_name)
      expect(row).to have_cell(:routeset_discriminator, exact_text: record.routeset_discriminator.display_name)
      expect(row).to have_cell(:created_at, exact_text: record.created_at.strftime('%F %T'))
      expect(row).to have_cell(:updated_at, exact_text: record.updated_at.strftime('%F %T'))
    end

    expect(index_page).to have_no_batch_actions
  end
end
