module Api
  module V1
    class BankTransferOrdersController < ApplicationController
      def create
        order = CheckoutOrderBuilder.new(checkout_params.merge(payment_method: :bank_transfer)).call
        order.payments.create!(provider: :manual, status: :initialized, amount: order.total)

        OrderMailer.order_received(order).deliver_later
        OrderMailer.internal_new_order(order).deliver_later

        render json: {
          data: OrderSerializer.new(order.reload).as_json
        }, status: :created
      rescue ActiveRecord::RecordInvalid => error
        render json: { error: error.record.errors.full_messages.to_sentence }, status: :unprocessable_entity
      rescue CheckoutOrderBuilder::InvalidCheckout => error
        render json: { error: error.message }, status: :unprocessable_entity
      rescue ActionController::ParameterMissing => error
        render json: { error: error.message }, status: :bad_request
      end

      private

      def checkout_params
        params.require(:checkout).permit(
          :customer_name,
          :customer_email,
          :customer_phone,
          :delivery_type,
          :delivery_address,
          :delivery_commune,
          :delivery_instructions,
          :requested_delivery_date,
          :requested_delivery_time,
          :notes,
          items: [ :product_id, :quantity ]
        )
      end
    end
  end
end
