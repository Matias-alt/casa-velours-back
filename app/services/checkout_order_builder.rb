class CheckoutOrderBuilder
  class InvalidCheckout < StandardError; end

  DELIVERY_FEES_BY_COMMUNE = {
    "vitacura" => 3500,
    "las condes" => 3500,
    "providencia" => 3500,
    "santiago" => 4500,
    "nunoa" => 4500,
    "ñuñoa" => 4500
  }

  DEFAULT_DELIVERY_FEE = 3500

  def initialize(params)
    @params = params
  end

  def call
    items = order_items_params
    products_by_id = Product.where(id: product_ids(items), active: true).index_by(&:id)
    raise InvalidCheckout, "One or more products are invalid" if products_by_id.size != product_ids(items).size

    Order.transaction do
      order = create_order!
      subtotal = create_order_items!(order, items, products_by_id)
      order.update!(subtotal:, delivery_fee: delivery_fee, total: subtotal + delivery_fee)
      order
    end
  end

  private

  attr_reader :params

  def create_order!
    Order.create!(
      customer_name: params[:customer_name],
      customer_email: params[:customer_email],
      customer_phone: params[:customer_phone],
      delivery_type: params[:delivery_type].presence || :delivery,
      delivery_address: params[:delivery_address],
      delivery_commune: params[:delivery_commune],
      delivery_instructions: params[:delivery_instructions],
      requested_delivery_date: params[:requested_delivery_date],
      requested_delivery_time: params[:requested_delivery_time],
      notes: params[:notes],
      payment_method: params[:payment_method].presence || :webpay
    )
  end

  def create_order_items!(order, items, products_by_id)
    items.sum do |item|
      quantity = item[:quantity].to_i
      raise InvalidCheckout, "Quantity must be greater than zero" if quantity <= 0

      product = products_by_id.fetch(item[:product_id].to_i)
      raise InvalidCheckout, "#{product.name} does not have enough stock" unless product.available_for_quantity?(quantity)

      order_item = order.order_items.create!(product:, quantity:)
      product.decrement_stock!(quantity)
      order_item.total_price
    end
  end

  def order_items_params
    params.fetch(:items, []).tap do |items|
      raise InvalidCheckout, "Your cart is empty" if items.blank?
    end
  end

  def product_ids(items)
    items.map { |item| item[:product_id].to_i }.uniq
  end

  def delivery_fee
    return 0 if params[:delivery_type] == "pickup"

    DELIVERY_FEES_BY_COMMUNE.fetch(params[:delivery_commune].to_s.downcase.strip, DEFAULT_DELIVERY_FEE)
  end
end
