class Cart < ApplicationRecord
  enum :status, { active: 0, converted: 1, abandoned: 2 }

  belongs_to :user, optional: true
  has_many :cart_items, dependent: :destroy

  validates :status, presence: true
end
