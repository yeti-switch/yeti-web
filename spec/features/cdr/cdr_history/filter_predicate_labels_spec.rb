# frozen_string_literal: true

RSpec.describe 'Cdrs index filter predicate labels' do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::CdrsIndexPage.new }

  before { visit cdrs_path }

  # Asserts the rendered operator options exactly match the labels resolved
  # from config/locales/ransack.en.yml (via the same path ActiveAdmin uses),
  # so the test stays in sync with the locale instead of hardcoding strings.
  def option_texts(filter)
    filter.root_element.all('option', visible: :all).map { |o| o.text.strip }
  end

  it 'labels string filter predicates from the locale' do
    expect(option_texts(index_page.filters.filter(:src_prefix_routing)))
      .to match_array(ransack_predicate_labels(:eq, :cont, :start, :end))
  end

  it 'labels numeric/integer filter predicates from the locale' do
    expect(option_texts(index_page.filters.filter(:id)))
      .to match_array(ransack_predicate_labels(:eq, :gt, :lt))
  end
end
