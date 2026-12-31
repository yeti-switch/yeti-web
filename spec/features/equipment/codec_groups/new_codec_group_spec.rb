# frozen_string_literal: true

RSpec.describe 'Create new Codec Group', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::CodecGroupsFormPage.new }
  let(:codec) { Codec.find_by!(name: 'G723/8000') }

  before do
    visit new_codec_group_path

    fill_in 'Name', with: 'test codec group'
    fill_in 'Ptime', with: '30'

    form_page.form.has_many(:codec_group_codecs).add.field(:codec_id).fill(codec.name)
  end

  it 'creates record' do
    expect {
      subject
      expect(form_page.flashes).to have_flash(:notice, 'Codec group was successfully created.')
    }.to change {
      CodecGroup.count
    }.by(1)
      .and change { CodecGroupCodec.count }.by(1)

    record = CodecGroup.last!
    expect(page).to have_current_path codec_group_path(record.id)

    expect(record).to have_attributes(name: 'test codec group', ptime: 30)
    expect(record.codec_group_codecs.size).to eq(1)
    expect(record.codec_group_codecs.first).to have_attributes(
                                                 codec_id: codec.id,
                                                 priority: 100,
                                                 dynamic_payload_type: nil,
                                                 format_parameters: '',
                                                 condition_id: CodecGroupCodec::CONDITION_ALWAYS
                                               )
  end

  context 'two codecs with same priority' do
    let(:gsm_codec) { Codec.find_by!(name: 'GSM/8000') }

    before do
      fill_in 'Name', with: 'c_group_with_two_codecs'

      form_page.form.has_many(:codec_group_codecs).fieldset(0).field(:priority).fill('50')

      second_codec = form_page.form.has_many(:codec_group_codecs).add
      second_codec.field(:codec_id).fill(gsm_codec.name)
      second_codec.field(:priority).fill('50')
    end

    it 'should have validations error and reload page' do
      expect {
        subject
        expect(form_page.form).to have_semantic_errors("Codec Group can't contain codecs with the same priority")
      }.to change {
        CodecGroup.count
      }.by(0)
        .and change { CodecGroupCodec.count }.by(0)

      expect(form_page.form.semantic_errors.size).to eq(1)
    end
  end
end
