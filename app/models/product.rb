class Product < ApplicationRecord
  belongs_to :category

  has_many :product_images, dependent: :destroy
  has_many :cart_items, dependent: :restrict_with_exception
  has_many :order_items, dependent: :nullify

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :category, presence: true
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }

  def available_for_quantity?(quantity)
    return active? unless stock_control_enabled?

    active? && stock_quantity >= quantity.to_i
  end

  def decrement_stock!(quantity)
    return unless stock_control_enabled?

    with_lock do
      raise ActiveRecord::RecordInvalid, self unless available_for_quantity?(quantity)

      update!(stock_quantity: stock_quantity - quantity.to_i)
    end
  end
end
