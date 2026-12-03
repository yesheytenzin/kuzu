
FactoryBot.define do
  factory :user do
    username { 'dendup' }
    email { 'dendup091@gmail.com' }
    password { '123456789' }
    is_verified { true }
  end
end
