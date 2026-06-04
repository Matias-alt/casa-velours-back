module Api
  module V1
    class ProductsController < ApplicationController
      def index
        products = Product
          .where(active: true)
          .includes(:category, :product_images)
          .joins(:category)
          .where(categories: { active: true })
          .order("categories.position ASC", "products.name ASC")

        render json: {
          data: products.map { |product| serialize_product(product) }
        }
      end

      private

      def serialize_product(product)
        {
          id: product.id,
          name: product.name,
          slug: product.slug,
          description: product.description,
          price: product.price,
          active: product.active,
          category: {
            id: product.category.id,
            name: product.category.name,
            slug: product.category.slug
          },
          images: product.product_images.sort_by(&:position).map do |image|
            {
              id: image.id,
              url: image.url,
              position: image.position,
              alt_text: image.alt_text
            }
          end
        }
      end
    end
  end
end
