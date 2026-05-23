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
FactoryBot.define do
  factory :core_user, class: "Core::User" do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password" }
    first_name { "John" }
    last_name { "Doe" }
    scope { :customer }

    trait :admin do
      scope { :admin }
    end
    trait :customer do
      scope { :customer }
    end
    trait :driver do
      scope { :driver }
    end

    trait :with_tenant do
      transient do
        tenant { association(:core_tenant) }
        role { :member }
      end

      after(:create) do |user, evaluator|
        create(:core_tenant_user, tenant: evaluator.tenant, user: user, role: evaluator.role)
      end
    end
  end
end
