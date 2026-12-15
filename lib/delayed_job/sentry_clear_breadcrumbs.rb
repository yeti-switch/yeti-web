# frozen_string_literal: true

class Delayed::SentryClearBreadcrumbsPlugin < Delayed::Plugin
  callbacks do |lifecycle|
    lifecycle.before(:invoke_job) do |_job|
      Sentry.get_current_scope&.clear_breadcrumbs if Sentry.initialized?
    end
  end
end

Delayed::Worker.plugins << Delayed::SentryClearBreadcrumbsPlugin
