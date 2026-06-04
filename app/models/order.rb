class Order < ApplicationRecord
  enum :status, {
    pending_payment: 0,
    paid: 1,
    preparing: 2,
    ready: 3,
    delivered: 4,
    cancelled: 5
  }

  enum :delivery_type, { pickup: 0, delivery: 1 }
  enum :payment_method, { webpay: 0, bank_transfer: 1 }

  belongs_to :user, optional: true
  has_many :order_items, dependent: :destroy
  has_many :payments, dependent: :destroy

  before_validation :set_order_number, if: -> { order_number.blank? }

  validates :order_number, presence: true, uniqueness: true
  validates :customer_name, presence: true
  validates :customer_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :customer_phone, presence: true, length: { minimum: 8, maximum: 20 }
  validates :delivery_address, presence: true, if: :delivery?
  validates :subtotal, numericality: { greater_than_or_equal_to: 0 }
  validates :delivery_fee, numericality: { greater_than_or_equal_to: 0 }
  validates :total, numericality: { greater_than_or_equal_to: 0 }
  validate :requested_delivery_date_is_not_too_soon

  private

  def set_order_number
    loop do
      self.order_number = "CV-#{Time.current.strftime("%Y%m%d")}-#{SecureRandom.alphanumeric(6).upcase}"
      break unless self.class.exists?(order_number:)
    end
  end

  def requested_delivery_date_is_not_too_soon
    return if requested_delivery_date.blank?

    minimum_date = Date.current + 2.days
    return if requested_delivery_date >= minimum_date

    errors.add(:requested_delivery_date, "must be at least 2 days from today")
  end
end
