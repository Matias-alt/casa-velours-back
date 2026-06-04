class EnhanceCheckoutBackend < ActiveRecord::Migration[8.1]
  def change
    change_table :orders, bulk: true do |t|
      t.date :requested_delivery_date
      t.time :requested_delivery_time
      t.string :delivery_commune
      t.string :delivery_instructions
      t.integer :payment_method, null: false, default: 0
      t.string :cancellation_reason
    end

    change_table :products, bulk: true do |t|
      t.integer :stock_quantity, null: false, default: 0
    end

    add_index :orders, :status
    add_index :orders, :payment_method
    add_index :orders, :created_at

    create_table :webpay_events do |t|
      t.references :payment, null: true, foreign_key: true
      t.string :event_type, null: false
      t.string :token
      t.integer :response_code
      t.jsonb :payload, default: {}, null: false

      t.timestamps
    end

    add_index :webpay_events, :event_type
    add_index :webpay_events, :token
  end
end
