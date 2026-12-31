# frozen_string_literal: true

# == Schema Information
#
# Table name: admin_users
# Database name: primary
#
#  id                     :integer(4)       not null, primary key
#  allowed_ips            :inet             is an Array
#  current_sign_in_at     :timestamptz
#  current_sign_in_ip     :string(255)
#  enabled                :boolean          default(TRUE)
#  encrypted_password     :string(255)      default(""), not null
#  last_sign_in_at        :timestamptz
#  last_sign_in_ip        :string(255)
#  oidc_raw_info          :jsonb
#  per_page               :jsonb            not null
#  provider               :string
#  remember_created_at    :timestamptz
#  reset_password_sent_at :timestamptz
#  reset_password_token   :string(255)
#  roles                  :string           not null, is an Array
#  saved_filters          :json             not null
#  saved_sortings         :jsonb            not null
#  sign_in_count          :integer(4)       default(0)
#  uid                    :string
#  username               :string           not null
#  visible_columns        :json             not null
#  created_at             :timestamptz      not null
#  updated_at             :timestamptz      not null
#
# Indexes
#
#  admin_users_username_idx                   (username) UNIQUE
#  index_admin_users_on_provider_and_uid      (provider,uid) UNIQUE WHERE ((provider IS NOT NULL) AND (uid IS NOT NULL))
#  index_admin_users_on_reset_password_token  (reset_password_token) UNIQUE
#
# Unique Constraints
#
#  admin_users_username_key  (username)
#

class AdminUser < ApplicationRecord
  include Yeti::ResourceStatus

  has_one :billing_contact, -> { order(:id) }, class_name: 'Billing::Contact', autosave: true
  has_many :billing_contacts, class_name: 'Billing::Contact'

  before_validation do
    self.roles = roles&.reject(&:blank?)
  end

  validates :email, format: { with: Billing::Contact::EMAIL_FORMAT, if: :validate_email? }
  validates :roles, presence: true

  before_validation :ensure_allowed_ips_format

  validates :allowed_ips,
            array_format: { without: /\s/, message: 'spaces are not allowed', allow_nil: true },
            array_uniqueness: { allow_nil: true }

  validate :validate_allowed_ips

  after_save do
    if @email.present?
      contact = billing_contact || build_billing_contact
      contact.update!(email: email)
    end
  end

  before_destroy :check_if_last
  before_destroy :destroy_billing_contacts

  def self.from_token_request(request)
    name = request.params[:auth].is_a?(Hash) && request.params[:auth][:username]
    name.present? ? find_by(username: name) : nil
  end

  def self.oidc?
    respond_to?(:omniauth_providers) && omniauth_providers.include?(:oidc)
  end

  def self.oidc_config
    Rails.root.join 'config/oidc.yml'
  end

  def self.oidc_config_exists?
    File.exist?(oidc_config)
  end

  def self.external_auth?
    oidc?
  end

  def self.available_roles
    list = (Rails.configuration.policy_roles&.keys || []).map(&:to_sym)
    list.push(RolePolicy.root_role) if RolePolicy.root_role.present?
    list
  end

  if oidc_config_exists?
    include AdminUserOidcHandler
  else
    include AdminUserDatabaseHandler
  end

  def allowed_ips=(value)
    value = value.split(',').map(&:strip).reject(&:blank?) if value.is_a? String
    self[:allowed_ips] = value
  end

  def email
    @email ||= billing_contact&.email
  end

  attr_writer :email

  def display_name
    username
  end

  def customized_update(params)
    if params[:password].present? || params[:password_confirmation].present?
      update_with_password params
    else
      update_without_password params.except(:password, :password_confirmation)
    end
  end

  def update_with_password(params, *options)
    if params[:password].blank?
      params.delete(:password)
      params.delete(:password_confirmation) if params[:password_confirmation].blank?
    end
    update(params, *options)
    clean_up_passwords
  end

  def active_for_authentication?
    super && enabled?
  end

  def validate_email?
    new_record? || @email.present?
  end

  ##### devise ####
  def email_required?
    false
  end

  def email_changed?
    false
  end

  # https://github.com/plataformatec/devise/issues/4542
  def will_save_change_to_email?
    false
  end

  private

  def destroy_billing_contacts
    billing_contacts.each do |contact|
      if contact.contractor_id.nil?
        contact.destroy!
      else
        contact.update_attribute(:admin_user_id, nil)
      end
    end
  end

  def check_if_last
    if self.class.count.zero?
      errors.add(:base, "Last admin user can't  be deleted")
      throw(:abort)
    end
  end

  def validate_allowed_ips
    return unless allowed_ips.is_a?(Array)

    allowed_ips.each do |raw_ip|
      IPAddr.new(raw_ip)
    end
  rescue IPAddr::Error => _e
    errors.add(:allowed_ips, :invalid)
  end

  def ensure_allowed_ips_format
    self.allowed_ips = nil if allowed_ips.blank?
  end
end
