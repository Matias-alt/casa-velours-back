class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product

  before_validation :set_prices

  validates :quantity, numericality: { greater_than: 0 }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }
  validates :total_price, numericality: { greater_than_or_equal_to: 0 }

  private

  def set_prices
    self.unit_price = product.price if unit_price.blank? && product.present?
    self.total_price = quantity.to_i * unit_price.to_i
  end
end
