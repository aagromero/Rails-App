# == Schema Information
#
# Table name: core_tenants
#
#  id               :bigint           not null, primary key
#  description      :text
#  identifier       :string           not null
#  industry         :integer
#  kalendar_enabled :boolean          default(FALSE), not null
#  katalog_enabled  :boolean          default(FALSE), not null
#  name             :string           not null
#  phone            :string
#  slug             :string           not null
#  status           :integer          default("active"), not null
#  tier             :integer          default("starter"), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_core_tenants_on_identifier  (identifier) UNIQUE
#  index_core_tenants_on_industry    (industry)
#  index_core_tenants_on_name        (name) UNIQUE
#  index_core_tenants_on_slug        (slug) UNIQUE
#  index_core_tenants_on_status      (status)
#  index_core_tenants_on_tier        (tier)
#
class Core::Tenant < ApplicationRecord
  enum :industry, { restaurant: 0, medical: 1, retail: 2 }
  enum :status,   { active: 0, inactive: 1 }
  enum :tier,     { starter: 0, pro: 1, enterprise: 2 }, default: :starter

  has_many :tenant_users, class_name: "Core::TenantUser", dependent: :destroy
  has_many :users, through: :tenant_users, source: :user

  validates :name, presence: true, uniqueness: true
  validates :slug, presence: true, uniqueness: true
  validates :tier, presence: true

  def self.ransackable_attributes(_auth_object = nil)
    %w[created_at id industry name slug status tier updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[]
  end

  def owner_email
    tenant_users.find_by(role: :owner)&.user&.email
  end

  def monthly_price
    { "starter" => 25, "pro" => 60, "enterprise" => 150 }[tier]
  end
end
