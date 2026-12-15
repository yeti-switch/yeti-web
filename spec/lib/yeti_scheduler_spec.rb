# frozen_string_literal: true

require 'yeti_scheduler'

RSpec.describe YetiScheduler do
  it 'has handlers' do
    expect(YetiScheduler._cron_handlers).to_not be_empty
    expect(YetiScheduler._every_handlers).to_not be_empty
  end

  describe '.start!' do
    subject do
      described_class.start!(*args)
    end

    let(:args) { [wait: true] }

    let(:scheduler_stub) { instance_double(described_class) }

    context 'when scheduler not started' do
      before do
        expect(described_class).to receive(:scheduler).once.ordered.and_return(nil)
      end

      it 'runs described_class instance' do
        expect(described_class).to receive(:new).with(*args).once.ordered.and_return(scheduler_stub)
        expect(described_class).to receive(:scheduler=).once.ordered.with(scheduler_stub)
        expect(described_class).to receive(:scheduler).once.ordered.and_return(scheduler_stub)
        expect(scheduler_stub).to receive(:run!).once.ordered
        subject
      end
    end

    context 'when scheduler already started' do
      before do
        expect(described_class).to receive(:scheduler).twice.and_return(scheduler_stub)
        expect(scheduler_stub).to receive(:running?).once.and_return(true)
      end

      it 'raises ArgumentError' do
        expect(described_class).to_not receive(:new)
        expect(described_class).to_not receive(:scheduler=)
        expect { subject }.to raise_error(ArgumentError, 'scheduler already started')
      end
    end
  end

  describe '#run!' do
    subject do
      described_instance.run!
    end

    let!(:described_instance) { described_class.new(*args) }

    let(:rufus_stub) { instance_double(Rufus::Scheduler) }
    before do
      expect(ApplicationRecord.connection_handler).to receive(:clear_active_connections!).with(:all).once
      expect(ApplicationRecord.connection_handler).to receive(:flush_idle_connections!).with(:all).once
      expect(Cdr::Base.connection_handler).to receive(:clear_active_connections!).with(:all).once
      expect(Cdr::Base.connection_handler).to receive(:flush_idle_connections!).with(:all).once

      expect(Rufus::Scheduler).to receive(:new).and_return(rufus_stub)
      described_class._cron_handlers.each do |handler_class|
        job_double = double
        time_double = double
        expect(rufus_stub).to receive(:cron)
          .with(handler_class.cron_line, handler_class.scheduler_options)
          .and_yield(job_double, time_double)

        # called when cron time is come but we yield it in test stub above to check #run_handler being run
        expect(described_instance).to receive(:run_handler)
          .with(handler_class, job_double, time_double)
          .once
      end
      described_class._every_handlers.each do |handler_class|
        job_double = double
        time_double = double
        expect(rufus_stub).to receive(:every)
          .with(handler_class.every_interval, handler_class.scheduler_options)
          .and_yield(job_double, time_double)

        # called when cron time is come but we yield it in test stub above to check #run_handler being run
        expect(described_instance).to receive(:run_handler)
          .with(handler_class, job_double, time_double)
          .once
      end
    end

    context 'with wait: true' do
      let(:args) { [wait: true] }

      it 'starts Rufus::Scheduler in blocking mode' do
        expect(rufus_stub).to receive(:join).once
        subject
      end
    end

    context 'with wait: false' do
      let(:args) { [wait: false] }

      it 'starts Rufus::Scheduler in non-blocking mode' do
        expect(rufus_stub).to_not receive(:join)
        subject
      end
    end
  end

  describe '#run_handler' do
    subject do
      described_instance.run_handler(handler_class, job_double, time_double)
    end

    let!(:described_instance) { described_class.new(wait: true) }
    let(:scheduler_options) { handler_class.scheduler_options }
    let!(:job_double) { instance_double(Rufus::Scheduler::CronJob, name: handler_name) }
    let!(:time_double) { instance_double(EtOrbi::EoTime) }

    before do
      expect(ApplicationRecord.connection_pool).to receive(:lease_connection).once.ordered
      expect(Cdr::Base.connection_pool).to receive(:lease_connection).once.ordered

      # We stubbing active record model because we required to stub connection_pool connect/release.
      # Without such stubs tests wil break.
      job_info_class = double
      stub_const('CronJobInfo', job_info_class)
      expect(job_info_class).to receive(:find_by!).with(name: handler_name).once.and_return(job_info_stub)
    end
    let(:job_info_stub) { double }
    let(:matcher_options_before) do
      satisfy do |options|
        expect(options).to be_a_kind_of(Scheduler::Base::RunOptions)
        expect(options.name).to eq(handler_name)
        expect(options.handler_class).to eq(handler_class)
        expect(options.job).to eq(job_double)
        expect(options.time).to eq(time_double)
        expect(options.started_at).to be_within(1).of(Time.zone.now)
        expect(options.ended_at).to be_nil
        expect(options.duration).to be_nil
        expect(options.success).to be_nil
        expect(options.exception).to be_nil
      end
    end

    shared_examples :runs_successfully do
      it 'runs successfully' do
        expect(CaptureError).to_not receive(:capture)
        subject
      end
    end

    shared_examples :runs_with_captured_exception do
      it 'captures the exception inside the clean job context' do
        inside_clean_context = false
        expect(CaptureError).to receive(:with_clean_context)
          .with(hash_including(tags: { component: 'YetiScheduler', job_name: handler_name }))
          .once
          .and_wrap_original do |original, *args, &block|
            inside_clean_context = true
            original.call(*args, &block)
          ensure
            inside_clean_context = false
          end
        expect(CaptureError).to receive(:capture).with(raised_exception).once.ordered do
          expect(inside_clean_context).to eq(true)
        end
        subject
      end
    end

    handlers = YetiScheduler._cron_handlers + YetiScheduler._every_handlers
    handlers.each do |handler|
      context "with cron handler_class #{handler}" do
        let!(:handler_class) { handler }
        let(:handler_name) { scheduler_options[:name] }

        context 'when handler executes successfully' do
          let(:matcher_options_after) do
            satisfy do |options|
              expect(options).to be_a_kind_of(Scheduler::Base::RunOptions)
              expect(options.name).to eq(handler_name)
              expect(options.handler_class).to eq(handler_class)
              expect(options.job).to eq(job_double)
              expect(options.time).to eq(time_double)
              expect(options.started_at).to be_within(1).of(Time.zone.now)
              expect(options.ended_at).to be_within(1).of(Time.zone.now)
              expect(options.duration).to be > 0
              expect(options.success).to eq(true)
              expect(options.exception).to be_nil
            end
          end
          let(:test_middleware) do
            Class.new(Scheduler::Middleware::Base) do
              def call(options)
                app.call(options)
                self.class.check!(options)
              end
            end
          end

          before do
            YetiScheduler.use(test_middleware)
            expect(handler_class).to receive(:call).with(matcher_options_before).once.ordered
            expect(test_middleware).to receive(:check!).with(matcher_options_after).once.ordered
            expect(ApplicationRecord.connection_pool).to receive(:release_connection).once.ordered
            expect(Cdr::Base.connection_pool).to receive(:release_connection).once.ordered

            expect(job_info_stub).to receive(:update!).with(
              {
                last_run_at: be_within(1).of(Time.zone.now),
                last_duration: be > 0,
                last_exception: nil
              }
            ).once
          end

          after do
            YetiScheduler._middlewares.pop
          end

          context 'with disabled prometheus' do
            before do
              allow(PrometheusConfig).to receive(:enabled?).and_return(false)
              expect(YetiCronJobProcessor).to_not receive(:collect)
            end

            include_examples :runs_successfully
          end

          context 'with enabled prometheus' do
            before do
              allow(PrometheusConfig).to receive(:enabled?).and_return(true)
              expect(YetiCronJobProcessor).to receive(:collect).with(
                name: handler_name,
                success: true,
                duration: be > 0
              ).once
            end

            include_examples :runs_successfully
          end
        end

        context 'when handler executes with exception' do
          let(:raised_exception) { StandardError.new('test') }
          before do
            expect(handler_class).to receive(:call).with(matcher_options_before).once.ordered.and_raise(raised_exception)
            expect(ApplicationRecord.connection_pool).to receive(:release_connection).once.ordered
            expect(Cdr::Base.connection_pool).to receive(:release_connection).once.ordered

            expect(job_info_stub).to receive(:update!).with(
              {
                last_run_at: be_within(1).of(Time.zone.now),
                last_duration: be > 0,
                last_exception: be_present
              }
            ).once
          end

          context 'with disabled prometheus' do
            before do
              allow(PrometheusConfig).to receive(:enabled?).and_return(false)
              expect(YetiCronJobProcessor).to_not receive(:collect)
            end

            include_examples :runs_with_captured_exception
          end

          context 'with enabled prometheus' do
            before do
              allow(PrometheusConfig).to receive(:enabled?).and_return(true)
              expect(YetiCronJobProcessor).to receive(:collect).with(
                name: handler_name,
                success: false,
                duration: be > 0
              ).once
            end

            include_examples :runs_with_captured_exception
          end
        end
      end
    end
  end
  # Every record logged by a run carries the job it belongs to, and - when the scheduler
  # is started with run_id - a uuid unique to that run, so that the records of one run
  # can be told apart from a concurrent or a previous one (lib/scheduler/base.rb).
  describe '#run_handler named log tags' do
    subject do
      described_instance.run_handler(handler_class, job_double, time_double)
    end

    let(:described_instance) { described_class.new(**scheduler_opts) }
    let(:scheduler_opts) { { wait: true } }
    let(:handler_class) { described_class._cron_handlers.first }
    let(:handler_name) { handler_class.scheduler_options[:name] }
    let!(:job_double) { instance_double(Rufus::Scheduler::CronJob, name: handler_name) }
    let!(:time_double) { instance_double(EtOrbi::EoTime) }

    # Tags are only visible while the run is in progress, so capture them from inside
    # the handler rather than after #run_handler returned.
    let(:tags_while_running) { [] }

    before do
      allow(ApplicationRecord.connection_pool).to receive(:lease_connection)
      allow(ApplicationRecord.connection_pool).to receive(:release_connection)
      allow(Cdr::Base.connection_pool).to receive(:lease_connection)
      allow(Cdr::Base.connection_pool).to receive(:release_connection)
      stub_const('CronJobInfo', double(find_by!: double(update!: true)))
      allow(handler_class).to receive(:call) { tags_while_running << SemanticLogger.named_tags.dup }
    end

    context 'when run_id is disabled' do
      it 'tags the job only, and generates no uuid' do
        expect(SecureRandom).not_to receive(:uuid)
        subject

        expect(tags_while_running).to eq([{ job: handler_class.name }])
      end
    end

    context 'when run_id is enabled' do
      let(:scheduler_opts) { { wait: true, run_id: true } }

      before { allow(SecureRandom).to receive(:uuid).and_return('11111111-2222-3333-4444-555555555555') }

      it 'tags the job and the run_id' do
        subject

        expect(tags_while_running).to eq(
          [{ job: handler_class.name, run_id: '11111111-2222-3333-4444-555555555555' }]
        )
      end
    end

    it 'does not leak the tags outside of the run' do
      subject

      expect(SemanticLogger.named_tags).to be_blank
    end
  end
end
