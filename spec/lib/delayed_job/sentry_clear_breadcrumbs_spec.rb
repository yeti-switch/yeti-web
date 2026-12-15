# frozen_string_literal: true

require 'delayed_job/sentry_clear_breadcrumbs'

RSpec.describe Delayed::SentryClearBreadcrumbsPlugin do
  # A fresh lifecycle instead of Delayed::Worker.lifecycle, so that the callbacks of the
  # plugin are not registered in the global one for the rest of the suite.
  let(:lifecycle) { Delayed::Lifecycle.new }
  let(:job) { instance_double(Delayed::Backend::ActiveRecord::Job) }
  let(:scope) { Sentry::Scope.new }

  before { described_class.callback_block.call(lifecycle) }

  def add_breadcrumb(message)
    scope.add_breadcrumb(Sentry::Breadcrumb.new(message:))
  end

  # @return [Array<String>] messages of the breadcrumbs the job would report.
  def breadcrumbs_while_invoking
    messages = nil
    lifecycle.run_callbacks(:invoke_job, job) do
      add_breadcrumb('job')
      messages = scope.breadcrumbs.to_h[:values].map { |crumb| crumb[:message] }
    end
    messages
  end

  context 'when Sentry is initialized' do
    before do
      allow(Sentry).to receive(:initialized?).and_return(true)
      allow(Sentry).to receive(:get_current_scope).and_return(scope)
    end

    it 'drops the breadcrumbs left by the worker before the job' do
      add_breadcrumb('stale')
      expect(breadcrumbs_while_invoking).to eq(['job'])
    end

    it 'does not carry the breadcrumbs of one job into the next' do
      breadcrumbs_while_invoking
      expect(breadcrumbs_while_invoking).to eq(['job'])
    end
  end

  context 'when Sentry is not initialized' do
    before { allow(Sentry).to receive(:initialized?).and_return(false) }

    it 'runs the job without touching the Sentry scope' do
      expect(Sentry).not_to receive(:get_current_scope)
      add_breadcrumb('stale')
      expect(breadcrumbs_while_invoking).to eq(%w[stale job])
    end
  end
end
