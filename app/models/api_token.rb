# frozen_string_literal: true
class ApiToken < ApplicationRecord
  belongs_to :user
  validates :token, presence: true, uniqueness: true

  before_create :generate_token

  private

  def generate_token
    self.token ||= SecureRandom.hex(32)
  end
end
