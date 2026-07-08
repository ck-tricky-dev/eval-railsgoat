# frozen_string_literal: true
class Webhook < ApplicationRecord
  belongs_to :user
  validates :callback_url, presence: true
  validates :event_type, presence: true, inclusion: { in: %w[pto_update pay_change profile_update] }
end
