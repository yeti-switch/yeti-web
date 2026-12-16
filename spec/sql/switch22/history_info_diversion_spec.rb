# frozen_string_literal: true

RSpec.describe 'switch22.history_info_diversion' do
  subject do
    SqlCaller::Yeti.select_all_serialized(
      "SELECT d.* FROM unnest(switch22.history_info_diversion(NULLIF(?, '')::json)) d",
      history_info.to_s
    ).map { |row| row.slice(:s, :u, :h, :p, :up_arr, :uh_arr, :np_arr) }
  end

  # RFC 6044 section 7.2: user1 (privacy), user2 (diverted to with cause 302),
  # target (diverted to with cause 486)
  let(:history_info) do
    [
      { s: 'sip', u: 'user1', h: 'example.com', uh_arr: ['Privacy=history'], np_arr: ['index=1'] },
      { s: 'sip', u: 'user2', h: 'example.com', up_arr: ['cause=302'], np_arr: ['index=1.1'] },
      { s: 'sip', u: 'target', h: 'example.com', p: 5070, up_arr: ['user=phone', 'cause=486'], np_arr: ['index=1.1.1'] }
    ].to_json
  end

  it 'gives one Diversion per diverting entry, newest first' do
    expect(subject).to eq(
      [
        { s: 'sip', u: 'user2', h: 'example.com', p: nil, up_arr: [], uh_arr: nil,
          np_arr: %w[reason=user-busy counter=1 privacy=off] },
        { s: 'sip', u: 'user1', h: 'example.com', p: nil, up_arr: [], uh_arr: nil,
          np_arr: %w[reason=unconditional counter=1 privacy=full] }
      ]
    )
  end

  context 'with causes without a Diversion reason and entries without cause' do
    let(:history_info) do
      [
        { s: 'sip', u: 'a', h: 'x.example', up_arr: ['transport=udp'] },
        { s: 'sip', u: 'b', h: 'x.example', up_arr: ['cause=500'] },
        { s: 'sip', u: 'c', h: 'x.example' },
        { s: 'sip', u: 'd', h: 'x.example', up_arr: ['Cause=408'] },
        { s: 'sip', u: 'e', h: 'x.example', up_arr: ['cause=480'] }
      ].to_json
    end

    it 'maps only RFC 4458 causes' do
      expect(subject.map { |d| [d[:u], d[:np_arr].first] }).to eq(
        [
          %w[d reason=deflection],
          %w[c reason=no-answer]
        ]
      )
    end
  end

  context 'with a cause on the first entry' do
    let(:history_info) { [{ s: 'sip', u: 'a', h: 'x.example', up_arr: ['cause=302'] }].to_json }

    it 'has no diverting entry' do
      expect(subject).to eq([])
    end
  end

  [nil, '[]', '{}'].each do |value|
    context "with #{value.inspect}" do
      let(:history_info) { value }

      it 'returns no Diversion' do
        expect(subject).to eq([])
      end
    end
  end
end
