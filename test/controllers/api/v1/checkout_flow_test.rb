require "test_helper"

module Api
  module V1
    class CheckoutFlowTest < ActionDispatch::IntegrationTest
      setup do
        @category = Category.create!(name: "Tartas", slug: "tartas", active: true)
        @product = Product.create!(
          category: @category,
          name: "Tarta de chocolate",
          slug: "tarta-de-chocolate",
          price: 3200,
          active: true,
          stock_control_enabled: false
        )
      end

      test "creates a webpay transaction and stores order records" do
        fake_client = Class.new do
          def create(**)
            { "token" => "token-123", "url" => "https://webpay.test/pay" }
          end
        end.new

        with_webpay_client(fake_client) do
          assert_difference -> { Order.count }, 1 do
            assert_difference -> { Payment.count }, 1 do
              post "/api/v1/webpay_transactions", params: { checkout: checkout_payload }, as: :json
            end
          end
        end

        assert_response :created
        order = Order.last
        payment = Payment.last

        assert_equal "pending_payment", order.status
        assert_equal 3200, order.subtotal
        assert_equal 3500, order.delivery_fee
        assert_equal 6700, order.total
        assert_equal "initialized", payment.status
        assert_equal "token-123", payment.token
        assert_equal 1, WebpayEvent.where(event_type: "create", token: "token-123").count
      end

      test "commits an approved webpay payment" do
        order = create_order_with_payment!
        payment = order.payments.create!(provider: :webpay, status: :initialized, amount: order.total, token: "token-456")
        fake_client = Class.new do
          def commit(token:)
            {
              "buy_order" => "CV-TEST",
              "authorization_code" => "1213",
              "payment_type_code" => "VD",
              "response_code" => 0,
              "installments_number" => 0
            }
          end
        end.new

        with_webpay_client(fake_client) do
          get "/api/v1/webpay_transactions/commit", params: { token_ws: payment.token }
        end

        assert_response :redirect
        assert_equal "paid", order.reload.status
        assert_equal "authorized", payment.reload.status
        assert_equal 0, payment.response_code
        assert_equal 1, WebpayEvent.where(event_type: "commit", token: "token-456").count
      end

      test "shows an order by order number" do
        order = create_order_with_payment!

        get "/api/v1/orders/#{order.order_number}"

        assert_response :success
        body = response.parsed_body.fetch("data")
        assert_equal order.order_number, body.fetch("order_number")
        assert_equal "pending_payment", body.fetch("status")
      end

      test "creates a bank transfer order" do
        assert_difference -> { Order.count }, 1 do
          assert_difference -> { Payment.count }, 1 do
            post "/api/v1/bank_transfer_orders", params: { checkout: checkout_payload }, as: :json
          end
        end

        assert_response :created
        assert_equal "bank_transfer", Order.last.payment_method
        assert_equal "manual", Payment.last.provider
      end

      private

      def checkout_payload
        {
          customer_name: "Cliente Prueba",
          customer_email: "cliente@example.com",
          customer_phone: "+56912345678",
          delivery_type: "delivery",
          delivery_address: "Av. Providencia 123",
          delivery_commune: "Providencia",
          delivery_instructions: "Depto 1",
          requested_delivery_date: Date.current + 2.days,
          requested_delivery_time: "15:30",
          notes: "Sin notas",
          items: [
            { product_id: @product.id, quantity: 1 }
          ]
        }
      end

      def create_order_with_payment!
        CheckoutOrderBuilder.new(checkout_payload).call
      end

      def with_webpay_client(fake_client)
        original_method = WebpayClient.method(:new)
        WebpayClient.define_singleton_method(:new) { fake_client }
        yield
      ensure
        WebpayClient.define_singleton_method(:new, original_method)
      end
    end
  end
end
