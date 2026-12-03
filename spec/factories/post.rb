FactoryBot.define do
  factory :post do
    title { "Sample Title" }
    body {'Sample Body'}
    user
  end
end