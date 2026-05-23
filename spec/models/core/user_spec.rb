# == Schema Information
#
# Table name: core_users
#
#  id               :bigint           not null, primary key
#  crypted_password :string
#  email            :string           not null
#  first_name       :string
#  last_name        :string
#  salt             :string
#  scope            :integer          not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_core_users_on_email       (email) UNIQUE
#  index_core_users_on_first_name  (first_name)
#  index_core_users_on_last_name   (last_name)
#  index_core_users_on_scope       (scope)
#
require "rails_helper"

RSpec.describe Core::User, type: :model do
  subject(:user) { build(:core_user, password: "password123") }

  describe "validations" do
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to allow_value("user@example.com").for(:email) }
    it { is_expected.not_to allow_value("notanemail").for(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }

    context "on create (password required)" do
      it "is invalid without password" do
        user_no_pwd = build(:core_user, password: nil)
        expect(user_no_pwd).not_to be_valid
        expect(user_no_pwd.errors[:password]).to be_present
      end

      it "is invalid with password shorter than 8 chars" do
        user_short = build(:core_user, password: "short")
        expect(user_short).not_to be_valid
        expect(user_short.errors[:password]).to be_present
      end

      it "is valid with password of 8+ chars" do
        expect(user).to be_valid
      end
    end

    context "on update (password not required when unchanged)" do
      it "is valid without re-providing password" do
        created = create(:core_user, password: "password123")
        created.first_name = "Updated"
        expect(created).to be_valid
      end

      it "validates length when new password is provided on update" do
        created = create(:core_user, password: "password123")
        created.password = "short"
        expect(created).not_to be_valid
        expect(created.errors[:password]).to be_present
      end

      it "accepts new password of 8+ chars on update" do
        created = create(:core_user, password: "password123")
        created.password = "newpassword123"
        expect(created).to be_valid
      end
    end
  end

  describe "scope enum" do
    it "defines :admin, :customer, :driver" do
      expect(Core::User.scopes.keys).to eq(%w[admin customer driver])
    end

    it "maps driver to integer 2" do
      expect(Core::User.scopes["driver"]).to eq(2)
    end

    it "responds to driver? predicate" do
      user = build_stubbed(:core_user, scope: :driver)
      expect(user.driver?).to be(true)
      expect(user.admin?).to be(false)
      expect(user.customer?).to be(false)
    end
  end

  describe 'associations' do
    it { is_expected.to have_many(:tenant_users).class_name('Core::TenantUser').dependent(:destroy) }
    it { is_expected.to have_many(:tenants).through(:tenant_users) }
  end

  describe '#primary_tenant' do
    let!(:tenant) { create(:core_tenant) }
    let!(:user_with_tenant) { create(:core_user, :with_tenant, tenant: tenant) }

    it 'returns the first tenant' do
      expect(user_with_tenant.primary_tenant).to eq(tenant)
    end

    it 'returns nil when user has no tenants' do
      user_without_tenant = create(:core_user)
      expect(user_without_tenant.primary_tenant).to be_nil
    end
  end
end
