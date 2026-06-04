class Payment < ApplicationRecord
  enum :provider, { webpay: 0, manual: 1 }
  enum :status, { initialized: 0, authorized: 1, failed: 2, refunded: 3 }

  belongs_to :order
  has_many :webpay_events, dependent: :nullify

  validates :amount, numericality: { greater_than_or_equal_to: 0 }
  validates :provider, presence: true
  validates :status, presence: true
end
