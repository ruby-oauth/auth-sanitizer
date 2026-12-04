# frozen_string_literal: true

require "auth/sanitizer"

setup do
  @sanitizer = Auth::Sanitizer::ValueSanitizer.new
  @nested_payload = {
    "user" => "alice",
    "access_token" => "ghp_superSecretTokenValue1234567890",
    "refresh_token" => "rt_anotherSecretValue987654321",
    "headers" => {
      "Authorization" => "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.payload.sig",
      "X-Request-Id" => "req-12345",
      "Cookie" => "session_id=abc123; client_secret=shhh"
    },
    "items" => Array.new(10) do |i|
      {
        "id" => i,
        "client_secret" => "sec_#{i}_abcdef",
        "url" => "https://api.example.com/v1/items?id=#{i}&access_token=tok_#{i}&page=1"
      }
    end
  }.freeze
  @log_lines = [
    %(Authorization: "Bearer super-secret-jwt-token" GET /v1/users),
    %({"client_secret": "top-secret-123", "user": "alice", "api_key": "ak_live_999"}),
    %(https://auth.example.com/token?client_secret=abc&access_token=xyz&grant_type=refresh_token),
    %({:password => "hunter2", :username => "alice", "refresh_token" => "rt_secret"})
  ].freeze
end

duel "value_sanitizer: sanitize nested hash payload" do
  @sanitizer.sanitize(@nested_payload)
end

duel "value_sanitizer: sanitize 4 log/header strings" do
  @log_lines.map { |line| @sanitizer.sanitize(line) }
end
