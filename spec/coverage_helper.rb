# frozen_string_literal: true

# https://github.com/irongut/CodeCoverageSummary/issues/102
module CoverageHelper
  module_function

  def start(parallel_number: nil)
    configure

    # Prevents generation result after test completed.
    # Use CoverageHelper.report to generate results.
    if parallel_number
      SimpleCov.at_exit { SimpleCov.result }
      SimpleCov.command_name "spec-#{parallel_number}"
    end

    SimpleCov.start 'rails'
  end

  def parallel_report
    configure

    project_root = File.expand_path('../', __dir__)
    SimpleCov.collate Dir[File.join(project_root, 'coverage/*/coverage/.resultset.json')], 'rails'
  end

  def configure
    require 'simplecov'
    require 'simplecov-cobertura'

    SimpleCov.configure do
      enable_coverage :branch

      formatter SimpleCov::Formatter::CoberturaFormatter

      group 'Admin Pages', 'app/admin/'
      group 'Decorators', 'app/decorators/'
      group 'Forms', 'app/forms/'
      group 'Policies', 'app/policies/'
      group 'JSONAPI Resources', 'app/resources/'
      group 'Services', 'app/services/'
      group 'Validators', 'app/validators/'
      group 'Libs', 'app/lib/'
      group 'Patches', 'lib/'

      skip '/bin/'
      skip '/ci/'
      skip '/config/'
      skip '/db/'
      skip '/debian/'
      skip '/doc/'
      skip '/log/'
      skip '/public/'
      skip '/script/'
      skip '/spec/'
      skip '/tmp/'
      skip '/vendor/'
      skip '/Rakefile'
    end
  end
end
