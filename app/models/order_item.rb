class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product, optional: true

  before_validation :set_product_snapshot, if: -> { product.present? }
  before_validation :set_total_price

  validates :product_name, presence: true
  validates :quantity, numericality: { greater_than: 0 }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }
  validates :total_price, numericality: { greater_than_or_equal_to: 0 }

  private

  def set_product_snapshot
    self.product_name = product.name if product_name.blank?
    self.unit_price = product.price if unit_price.blank?
  end

  def set_total_price
    self.total_price = quantity.to_i * unit_price.to_i
  end
end
