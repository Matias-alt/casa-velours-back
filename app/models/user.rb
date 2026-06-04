class User < ApplicationRecord
  has_secure_password

  enum :role, { customer: 0, admin: 1 }

  has_many :carts, dependent: :nullify
  has_many :orders, dependent: :nullify

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :role, presence: true
end
