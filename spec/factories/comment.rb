
FactoryBot.define do
  factory :comment do
    body {'Comment body'}
    post_id
    user_id
  end
end