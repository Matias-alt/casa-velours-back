class OrderSerializer
  def initialize(order)
    @order = order
  end

  def as_json(*)
    {
      order_number: order.order_number,
      status: order.status,
      payment_method: order.payment_method,
      subtotal: order.subtotal,
      delivery_fee: order.delivery_fee,
      total: order.total,
      customer: {
        name: order.customer_name,
        email: order.customer_email,
        phone: order.customer_phone
      },
      delivery: {
        type: order.delivery_type,
        address: order.delivery_address,
        commune: order.delivery_commune,
        instructions: order.delivery_instructions,
        requested_date: order.requested_delivery_date,
        requested_time: order.requested_delivery_time&.strftime("%H:%M")
      },
      notes: order.notes,
      items: order.order_items.map { |item| serialize_item(item) },
      payments: order.payments.map { |payment| serialize_payment(payment) },
      created_at: order.created_at,
      updated_at: order.updated_at
    }
  end

  private

  attr_reader :order

  def serialize_item(item)
    {
      product_id: item.product_id,
      product_name: item.product_name,
      quantity: item.quantity,
      unit_price: item.unit_price,
      total_price: item.total_price
    }
  end

  def serialize_payment(payment)
    {
      provider: payment.provider,
      status: payment.status,
      amount: payment.amount,
      response_code: payment.response_code,
      authorization_code: payment.authorization_code,
      payment_type_code: payment.payment_type_code,
      installments_number: payment.installments_number,
      paid_at: payment.paid_at
    }
  end
end
