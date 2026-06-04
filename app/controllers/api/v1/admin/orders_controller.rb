module Api
  module V1
    module Admin
      class OrdersController < ApplicationController
        def index
          orders = Order
            .includes(:order_items, :payments)
            .order(created_at: :desc)
            .limit(limit)

          orders = orders.where(status: params[:status]) if params[:status].present? && Order.statuses.key?(params[:status])

          render json: {
            data: orders.map { |order| OrderSerializer.new(order).as_json }
          }
        end

        def update
          order = Order.find_by!(order_number: params[:id])
          order.update!(order_params)

          render json: { data: OrderSerializer.new(order.reload).as_json }
        rescue ActiveRecord::RecordInvalid => error
          render json: { error: error.record.errors.full_messages.to_sentence }, status: :unprocessable_entity
        rescue ActiveRecord::RecordNotFound
          render json: { error: "Order not found" }, status: :not_found
        end

        private

        def order_params
          params.require(:order).permit(:status, :cancellation_reason)
        end

        def limit
          [[ params.fetch(:limit, 50).to_i, 1 ].max, 100 ].min
        end
      end
    end
  end
end
