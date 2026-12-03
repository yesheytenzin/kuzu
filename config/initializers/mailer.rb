Rails.application.configure do
  Resend.api_key = ENV.fetch('RESEND_API_KEY')
end