module Api
  module V1
    class OrdersController < ApplicationController
      def show
        order = Order.includes(:order_items, :payments).find_by!(order_number: params[:id])

        render json: { data: OrderSerializer.new(order).as_json }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Order not found" }, status: :not_found
      end
    end
  end
end
