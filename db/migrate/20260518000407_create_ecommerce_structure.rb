class CreateEcommerceStructure < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :phone
      t.string :password_digest, null: false
      t.integer :role, null: false, default: 0

      t.timestamps
    end

    add_index :users, :email, unique: true

    create_table :categories do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.integer :position, default: 0
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :categories, :slug, unique: true

    create_table :products do |t|
      t.references :category, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description
      t.integer :price, null: false
      t.boolean :active, null: false, default: true
      t.boolean :stock_control_enabled, null: false, default: false

      t.timestamps
    end

    add_index :products, :slug, unique: true

    create_table :product_images do |t|
      t.references :product, null: false, foreign_key: true
      t.string :url, null: false
      t.integer :position, default: 0
      t.string :alt_text

      t.timestamps
    end

    create_table :carts do |t|
      t.references :user, null: true, foreign_key: true
      t.string :guest_token
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :carts, :guest_token, unique: true

    create_table :cart_items do |t|
      t.references :cart, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :quantity, null: false, default: 1
      t.integer :unit_price, null: false
      t.integer :total_price, null: false

      t.timestamps
    end

    create_table :orders do |t|
      t.references :user, null: true, foreign_key: true
      t.string :order_number, null: false
      t.integer :status, null: false, default: 0
      t.integer :subtotal, null: false, default: 0
      t.integer :delivery_fee, null: false, default: 0
      t.integer :total, null: false, default: 0
      t.string :customer_name, null: false
      t.string :customer_email, null: false
      t.string :customer_phone, null: false
      t.integer :delivery_type, null: false, default: 0
      t.text :delivery_address
      t.text :notes

      t.timestamps
    end

    add_index :orders, :order_number, unique: true

    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, null: true, foreign_key: true
      t.string :product_name, null: false
      t.integer :quantity, null: false, default: 1
      t.integer :unit_price, null: false
      t.integer :total_price, null: false

      t.timestamps
    end

    create_table :payments do |t|
      t.references :order, null: false, foreign_key: true
      t.integer :provider, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.integer :amount, null: false
      t.string :token
      t.string :transaction_id
      t.string :authorization_code
      t.string :payment_type_code
      t.integer :response_code
      t.integer :installments_number
      t.datetime :paid_at
      t.jsonb :raw_response, default: {}

      t.timestamps
    end
  end
end
