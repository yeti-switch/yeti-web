# frozen_string_literal: true

RSpec.describe 'Index Log Logic Log', type: :feature do
  include_context :login_as_admin

  subject { visit logic_logs_path }

  let(:index_page) { ActiveAdminPages::LogicLogsIndexPage.new }
  let!(:logic_logs) do
    [
      FactoryBot.create(:logic_log),
      FactoryBot.create(:logic_log, msg: '1' * 105)
    ]
  end

  it 'should correct render table' do
    subject

    logic_logs.each do |logic_log|
      row = index_page.table.row(logic_log.id)
      expect(row).to have_cell(:id, exact_text: logic_log.id.to_s)
      expect(row).to have_cell(:txid, exact_text: logic_log.txid.to_s)
      expect(row).to have_cell(:level, exact_text: logic_log.level.to_s)
      expect(row).to have_cell(:source, exact_text: logic_log.source)

      msg = logic_log.msg.length > 100 ? logic_log.msg[0...100] << '...' : logic_log.msg
      expect(row).to have_cell(:msg, exact_text: msg)
    end
  end
end
