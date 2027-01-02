# frozen_string_literal: true

RSpec.describe Report::CdrFilters do
  subject(:filters) { described_class.new(attributes) }

  let(:sql) { filters.apply_to(Cdr::Cdr.all).to_sql }

  it 'has only existing CDR columns' do
    expect(described_class::FIELDS.keys.map(&:to_s) - Cdr::Cdr.column_names).to eq []
  end

  described_class::CONDITIONS.each do |name, (field, operator)|
    it "applies #{name}" do
      kind = described_class::FIELDS[field]
      value = { inet: '10.0.0.0/8', boolean: 'false' }.fetch(kind, '12')
      value = 'true' if operator == :null
      value = [value] if described_class.array_condition?(field, operator)
      filters = described_class.new(name => value)
      expect(filters).to be_valid
      expect(filters).not_to be_blank
      scope = filters.apply_to(Cdr::Cdr.all)
      expect(scope.to_sql).to match(/WHERE.*#{field}/)
      expect { scope.limit(1).to_a }.not_to raise_error
      expect(described_class.new(JSON.parse(filters.to_json))).to eq filters
    end
  end

  describe 'routing tags' do
    before { Cdr::Cdr.add_partition_for(Time.current) }

    let!(:cdrs) do
      [[230], [230, 231], [231], [], nil].map { |tags| create(:cdr, time_start: Time.current, routing_tag_ids: tags) }
    end

    {
      { routing_tag_ids_eq: ['230'] } => [0],
      { routing_tag_ids_eq: %w[231 230] } => [1],
      { routing_tag_ids_contains_any: %w[230 231] } => [0, 1, 2],
      { routing_tag_ids_contains_all: %w[230 231] } => [1],
      { routing_tag_ids_contains_none: ['230'] } => [2, 3, 4],
      { routing_tag_ids_null: true } => [3, 4],
      { routing_tag_ids_null: false } => [0, 1, 2]
    }.each do |conditions, expected|
      it "finds CDRs by #{conditions}" do
        scope = described_class.new(conditions).apply_to(Cdr::Cdr.where(id: cdrs.map(&:id)))
        expect(scope.pluck(:id)).to match_array(expected.map { |index| cdrs[index].id })
      end
    end
  end

  context 'with false loaded from jsonb' do
    let(:attributes) { { 'success_eq' => false } }

    it 'applies condition' do
      expect(filters).not_to be_blank
      expect(sql).to include('"success" = FALSE')
    end
  end

  context 'with SQL in string value' do
    let(:attributes) { { src_prefix_in_eq: "1' OR 1=1 --" } }

    it 'quotes value' do
      expect(sql).to include(%q("src_prefix_in" = '1'' OR 1=1 --'))
    end
  end

  [
    { duration_eq: '0 OR 1=1' },
    { duration_eq: '' },
    { customer_id_in: %w[1 abc] },
    { customer_id_in: [] },
    { success_eq: 'maybe' },
    { vendor_price_lt: '1;' },
    { src_prefix_in_eq: ' ' },
    { src_prefix_in_eq: { a: 1 } },
    { auth_orig_ip_covers: "10.0.0.1'" },
    { auth_orig_ip_covers: '10.0.0.1/33' },
    { routing_tag_ids_eq: ['230}'] },
    { routing_tag_ids_eq: [40_000] },
    { '1=1 OR id_eq': '1' }
  ].each do |invalid_attributes|
    context "with #{invalid_attributes}" do
      let(:attributes) { invalid_attributes }

      it 'is invalid and never applied' do
        expect(filters).to be_invalid
        expect { sql }.to raise_error(ArgumentError)
      end
    end
  end

  context 'with comma separated string' do
    let(:attributes) { { lega_disconnect_code_in: "486, 487\r\n503" } }

    it 'splits value' do
      expect(filters).to be_valid
      expect(filters.lega_disconnect_code_in).to eq [486, 487, 503]
    end
  end
end
