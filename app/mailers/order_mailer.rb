class OrderMailer < ApplicationMailer
  def order_received(order)
    @order = order

    mail(
      to: @order.customer_email,
      subject: "Recibimos tu pedido #{@order.order_number}"
    )
  end

  def internal_new_order(order)
    @order = order

    mail(
      to: ENV.fetch("ORDERS_NOTIFICATION_EMAIL", "pedidos@casavelours.cl"),
      subject: "Nuevo pedido #{@order.order_number}"
    )
  end
end
