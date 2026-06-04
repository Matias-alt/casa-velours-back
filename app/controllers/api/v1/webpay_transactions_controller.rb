module Api
  module V1
    class WebpayTransactionsController < ApplicationController
      def create
        order = CheckoutOrderBuilder.new(checkout_params.merge(payment_method: :webpay)).call
        payment = order.payments.create!(provider: :webpay, status: :initialized, amount: order.total)
        response = WebpayClient.new.create(
          buy_order: order.order_number,
          session_id: payment.id.to_s,
          amount: order.total,
          return_url: webpay_commit_url
        )

        payment.update!(token: response.fetch("token"), raw_response: response)
        log_webpay_event(payment:, event_type: "create", token: response.fetch("token"), payload: response)

        render json: {
          data: {
            order_number: order.order_number,
            token: response.fetch("token"),
            url: response.fetch("url"),
            redirect_url: response.fetch("url"),
            amount: order.total
          }
        }, status: :created
      rescue ActiveRecord::RecordInvalid => error
        render json: { error: error.record.errors.full_messages.to_sentence }, status: :unprocessable_entity
      rescue ActionController::ParameterMissing => error
        render json: { error: error.message }, status: :bad_request
      rescue CheckoutOrderBuilder::InvalidCheckout => error
        render json: { error: error.message }, status: :unprocessable_entity
      rescue WebpayClient::Error => error
        render json: { error: error.message }, status: :bad_gateway
      end

      def commit
        token = params[:token_ws].presence || params[:TBK_TOKEN].presence
        payment = Payment.find_by!(token: token)
        return redirect_to(frontend_payment_result_url(payment.order, "paid"), allow_other_host: true) if payment.authorized?

        if params[:TBK_TOKEN].present? && params[:token_ws].blank?
          payment.update!(status: :failed, raw_response: params.to_unsafe_h)
          payment.order.update!(status: :cancelled, cancellation_reason: "Webpay transaction was cancelled or expired")
          log_webpay_event(payment:, event_type: "abort", token:, payload: params.to_unsafe_h)
          return redirect_to frontend_payment_result_url(payment.order, "cancelled"), allow_other_host: true
        end

        response = WebpayClient.new.commit(token: token)
        log_webpay_event(
          payment:,
          event_type: "commit",
          token:,
          response_code: response["response_code"],
          payload: response
        )

        if response["response_code"].to_i.zero?
          authorize_payment!(payment, response)
          OrderMailer.order_received(payment.order).deliver_later
          OrderMailer.internal_new_order(payment.order).deliver_later
          redirect_to frontend_payment_result_url(payment.order, "paid"), allow_other_host: true
        else
          payment.update!(status: :failed, response_code: response["response_code"], raw_response: response)
          redirect_to frontend_payment_result_url(payment.order, "failed"), allow_other_host: true
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Payment not found" }, status: :not_found
      rescue WebpayClient::Error => error
        render json: { error: error.message }, status: :bad_gateway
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

      def authorize_payment!(payment, response)
        Payment.transaction do
          payment.with_lock do
            return if payment.authorized?

            payment.update!(
              status: :authorized,
              transaction_id: response["buy_order"],
              authorization_code: response["authorization_code"],
              payment_type_code: response["payment_type_code"],
              response_code: response["response_code"],
              installments_number: response["installments_number"],
              paid_at: Time.current,
              raw_response: response
            )
            payment.order.update!(status: :paid)
          end
        end
      end

      def log_webpay_event(payment:, event_type:, token:, payload:, response_code: nil)
        WebpayEvent.create!(
          payment:,
          event_type:,
          token:,
          response_code:,
          payload:
        )
      end

      def webpay_commit_url
        base_url = ENV.fetch("API_PUBLIC_URL", request.base_url)
        "#{base_url}/api/v1/webpay_transactions/commit"
      end

      def frontend_payment_result_url(order, status)
        frontend_url = ENV.fetch("FRONTEND_URL", "http://localhost:5173")
        "#{frontend_url}/payment-result?status=#{status}&order_number=#{order.order_number}"
      end
    end
  end
end
