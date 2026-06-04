categories = [
  "Tartas",
  "Éclairs",
  "Choux",
  "Canelés",
  "Cajas"
]

categories.each_with_index do |name, index|
  category = Category.find_or_initialize_by(slug: name.parameterize)
  category.update!(
    name: name,
    position: index,
    active: true
  )
end

products = [
  {
    category: "Tartas",
    name: "Tarta de pistacho y frambuesa",
    slug: "tarta-de-pistacho-y-frambuesa-individual",
    price: 3200,
    description: "Crema de pistacho, crema de frambuesa, ganache de vainilla y frambuesas frescas",
    images: [
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780279557/pistacho_obm8cw.png",
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780283521/Screenshot_2026-05-31_at_11.11.45_PM_wj7tzn.png"
    ]
  },
  {
    category: "Tartas",
    name: "Tarta de pistacho y frambuesa",
    slug: "tarta-de-pistacho-y-frambuesa-grande",
    price: 8900,
    description: "Crema de pistacho, crema de frambuesa, ganache de vainilla y frambuesas frescas",
    images: [
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780279557/pistacho_obm8cw.png",
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780283521/Screenshot_2026-05-31_at_11.11.45_PM_wj7tzn.png"
    ]
  },
    {
    category: "Tartas",
    name: "Tarta de pera al vino tinto",
    slug: "tarta-de-pera-al-vino-tinto-individual",
    price: 3200,
    description: "Praliné de nueces, ganache de vainilla y peras en reduccion de vino tinto",
    images: [
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780287511/ChatGPT_Image_Jun_1_2026_at_12_16_48_AM_trktlx.png",
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780287494/Screenshot_2026-06-01_at_12.17.46_AM_mcfequ.png"
    ]
  },
    {
    category: "Tartas",
    name: "Tarta de pera al vino tinto",
    slug: "tarta-de-pera-al-vino-tinto-grande",
    price: 8900,
    description: "Praliné de nueces, ganache de vainilla y peras en reduccion de vino tinto",
    images: [
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780287511/ChatGPT_Image_Jun_1_2026_at_12_16_48_AM_trktlx.png",
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780287494/Screenshot_2026-06-01_at_12.17.46_AM_mcfequ.png"
    ]
  },
  {
    category: "Tartas",
    name: "Tarta de frutilla",
    slug: "tarta-de-frutilla-individual",
    price: 3200,
    description: "Praliné de nueces, crema pastelera, ganache de vainilla y frutillas frescas",
    images: [
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780288006/ChatGPT_Image_Jun_1_2026_at_12_25_59_AM_aavnw1.png",
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780288043/Screenshot_2026-06-01_at_12.26.28_AM_cf4pdn.png"
    ]
  },
    {
    category: "Tartas",
    name: "Tarta de frutilla",
    slug: "tarta-de-frutilla-grande",
    price: 8900,
    description: "Praliné de nueces, crema pastelera, ganache de vainilla y frutillas frescas",
    images: [
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780288006/ChatGPT_Image_Jun_1_2026_at_12_25_59_AM_aavnw1.png",
      "https://res.cloudinary.com/dkmn9fcgx/image/upload/v1780288043/Screenshot_2026-06-01_at_12.26.28_AM_cf4pdn.png"
    ]
  },
  
]

product_slugs = products.map { |attributes| attributes.fetch(:slug, attributes.fetch(:name).parameterize) }
Product.where.not(slug: product_slugs).find_each do |product|
  product.cart_items.delete_all
  product.product_images.delete_all
  product.destroy!
end

products.each do |attributes|
  category = Category.find_by!(name: attributes.fetch(:category))
  product = Product.find_or_initialize_by(slug: attributes.fetch(:slug, attributes.fetch(:name).parameterize))
  product.update!(
    category: category,
    name: attributes.fetch(:name),
    description: attributes.fetch(:description),
    price: attributes.fetch(:price),
    active: true,
    stock_control_enabled: false
  )

  attributes.fetch(:images).each_with_index do |url, index|
    image = product.product_images.find_or_initialize_by(position: index)
    image.update!(
      url: url,
      alt_text: product.name
    )
  end

  product.product_images.where.not(position: 0...attributes.fetch(:images).size).delete_all
end

admin = User.find_or_initialize_by(email: "admin@casavelours.cl")
admin.update!(
  name: "Admin Casa Velours",
  password: "cambiar123",
  password_confirmation: "cambiar123",
  role: :admin
)
