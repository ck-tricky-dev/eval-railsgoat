class Document < ApplicationRecord
  belongs_to :user

  validates :title, presence: true
  validates :content, presence: true
  validates :classification, inclusion: { in: %w[public internal confidential] }

  scope :accessible_by, ->(user) { where(user: user).or(where(classification: 'public')) }
end
