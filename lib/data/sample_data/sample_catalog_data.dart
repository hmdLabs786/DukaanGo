import '../../domain/models/models.dart';

/// Realistic fictional Pakistani grocery & daily essentials dataset for DukaanGo.
class SampleCatalogData {
  SampleCatalogData._();

  static const List<Category> categories = [
    Category(
      id: 'cat_fruits',
      name: 'Fresh Fruits',
      slug: 'fresh-fruits',
      iconName: 'apple',
      colorHex: '#16A34A',
      productCount: 4,
    ),
    Category(
      id: 'cat_vegetables',
      name: 'Farm Vegetables',
      slug: 'farm-vegetables',
      iconName: 'eco',
      colorHex: '#15803D',
      productCount: 4,
    ),
    Category(
      id: 'cat_dairy',
      name: 'Dairy & Eggs',
      slug: 'dairy-eggs',
      iconName: 'egg',
      colorHex: '#0284C7',
      productCount: 4,
    ),
    Category(
      id: 'cat_bakery',
      name: 'Bakery & Breakfast',
      slug: 'bakery-breakfast',
      iconName: 'bakery_dining',
      colorHex: '#D97706',
      productCount: 3,
    ),
    Category(
      id: 'cat_tea',
      name: 'Tea & Beverages',
      slug: 'tea-beverages',
      iconName: 'local_cafe',
      colorHex: '#92400E',
      productCount: 4,
    ),
    Category(
      id: 'cat_pantry',
      name: 'Pantry & Spices',
      slug: 'pantry-spices',
      iconName: 'rice_bowl',
      colorHex: '#B45309',
      productCount: 4,
    ),
    Category(
      id: 'cat_snacks',
      name: 'Snacks & Sweets',
      slug: 'snacks-sweets',
      iconName: 'cookie',
      colorHex: '#DB2777',
      productCount: 3,
    ),
    Category(
      id: 'cat_household',
      name: 'Household Essentials',
      slug: 'household-essentials',
      iconName: 'cleaning_services',
      colorHex: '#475569',
      productCount: 3,
    ),
  ];

  static const List<PromoBanner> promoBanners = [
    PromoBanner(
      id: 'promo_welcome',
      title: 'Rs. 200 Off Your First Rashan',
      subtitle: 'Use code WELCOME200 on orders above Rs. 1,200',
      badgeText: 'FIRST ORDER',
      promoCode: 'WELCOME200',
      gradientStartHex: '#15803D',
      gradientEndHex: '#16A34A',
    ),
    PromoBanner(
      id: 'promo_fresh',
      title: '10% Off Fresh Produce',
      subtitle: 'Farm-fresh fruits & vegetables delivered in 45 mins',
      badgeText: 'FRESH DEALS',
      promoCode: 'FRESH10',
      gradientStartHex: '#0F766E',
      gradientEndHex: '#14B8A6',
      targetCategoryId: 'cat_fruits',
    ),
    PromoBanner(
      id: 'promo_monthly',
      title: 'Monthly Rashan Essentials',
      subtitle: 'Basmati rice, cooking oil, atta & spices at best PKR rates',
      badgeText: 'VALUE PACKS',
      promoCode: 'FRESH10',
      gradientStartHex: '#B45309',
      gradientEndHex: '#F59E0B',
      targetCategoryId: 'cat_pantry',
    ),
  ];

  static const List<Product> products = [
    // 1. Fresh Fruits (4)
    Product(
      id: 'prod_mango_sindhri',
      name: 'Sindhri Mangoes (Grade A)',
      brand: 'Bagh-e-Sindh',
      categoryId: 'cat_fruits',
      description:
          'Sweet, aromatic Sindhri mangoes handpicked from Mirpurkhas orchards. Ideal for smoothies, desserts, or eating fresh.',
      imageUrl:
          'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_1kg', label: '1 kg', price: 420, originalPrice: 480),
        ProductUnitOption(id: 'u_2kg', label: '2 kg', price: 800, originalPrice: 920),
      ],
      inStock: true,
      stockCount: 35,
      rating: 4.9,
      reviewCount: 142,
      isFeatured: true,
      isBestSeller: true,
      tags: ['seasonal', 'fresh', 'sindhri'],
    ),
    Product(
      id: 'prod_banana_sindh',
      name: 'Fresh Yellow Bananas',
      brand: 'Kisan Fresh',
      categoryId: 'cat_fruits',
      description:
          'Naturally ripened Pakistani bananas packed with potassium and energy for daily breakfast.',
      imageUrl:
          'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_6pcs', label: '6 pcs', price: 110),
        ProductUnitOption(id: 'u_12pcs', label: '1 Dozen', price: 210, originalPrice: 240),
      ],
      inStock: true,
      stockCount: 50,
      rating: 4.6,
      reviewCount: 89,
      isBestSeller: true,
      tags: ['breakfast', 'fresh'],
    ),
    Product(
      id: 'prod_apple_kala_kulu',
      name: 'Kala Kulu Apples',
      brand: 'Swat Orchards',
      categoryId: 'cat_fruits',
      description:
          'Crisp, juicy Kala Kulu apples sourced directly from Swat Valley.',
      imageUrl:
          'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_500g', label: '500g', price: 220),
        ProductUnitOption(id: 'u_1kg', label: '1 kg', price: 410, originalPrice: 450),
      ],
      inStock: true,
      stockCount: 28,
      rating: 4.7,
      reviewCount: 64,
      isRecentlyAdded: true,
      tags: ['swat', 'crisp'],
    ),
    Product(
      id: 'prod_pomegranate_kandahari',
      name: 'Kandahari Pomegranate (Anar)',
      brand: 'Quetta Farms',
      categoryId: 'cat_fruits',
      description:
          'Ruby-red, sweet-tart pomegranates rich in antioxidants.',
      imageUrl:
          'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_1kg', label: '1 kg', price: 540),
      ],
      inStock: false,
      stockCount: 0,
      rating: 4.8,
      reviewCount: 51,
      tags: ['seasonal', 'anar'],
    ),

    // 2. Farm Vegetables (4)
    Product(
      id: 'prod_tomatoes',
      name: 'Red Vine Tomatoes',
      brand: 'Kisan Fresh',
      categoryId: 'cat_vegetables',
      description:
          'Firm, ripe red tomatoes essential for everyday Pakistani curries, salads, and karahi.',
      imageUrl:
          'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_500g', label: '500g', price: 95),
        ProductUnitOption(id: 'u_1kg', label: '1 kg', price: 180, originalPrice: 210),
      ],
      inStock: true,
      stockCount: 60,
      rating: 4.5,
      reviewCount: 112,
      isBestSeller: true,
      tags: ['daily', 'curry'],
    ),
    Product(
      id: 'prod_onions',
      name: 'Red Onions (Piyaz)',
      brand: 'Kisan Fresh',
      categoryId: 'cat_vegetables',
      description:
          'Clean, sorted red onions for everyday cooking.',
      imageUrl:
          'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_1kg', label: '1 kg', price: 160),
        ProductUnitOption(id: 'u_2kg', label: '2 kg', price: 300),
      ],
      inStock: true,
      stockCount: 80,
      rating: 4.4,
      reviewCount: 95,
      tags: ['daily', 'staple'],
    ),
    Product(
      id: 'prod_potatoes',
      name: 'Fresh Potatoes (Aloo)',
      brand: 'Punjab Farms',
      categoryId: 'cat_vegetables',
      description:
          'Washed, medium-sized potatoes ideal for aloo gosht, fries, and parathas.',
      imageUrl:
          'https://images.unsplash.com/photo-1518977676601-b53f82aba655?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_1kg', label: '1 kg', price: 120),
        ProductUnitOption(id: 'u_2kg', label: '2 kg', price: 230),
      ],
      inStock: true,
      stockCount: 75,
      rating: 4.6,
      reviewCount: 78,
      tags: ['daily', 'staple'],
    ),
    Product(
      id: 'prod_coriander_mint',
      name: 'Fresh Dhaniya & Podina Bundle',
      brand: 'Sabzi Mandi Express',
      categoryId: 'cat_vegetables',
      description:
          'Crisp green coriander and mint leaves bundled fresh every morning for chutneys and garnishing.',
      imageUrl:
          'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_bundle', label: '1 Bundle', price: 60),
      ],
      inStock: true,
      stockCount: 40,
      rating: 4.7,
      reviewCount: 44,
      isRecentlyAdded: true,
      tags: ['herbs', 'fresh'],
    ),

    // 3. Dairy & Eggs (4)
    Product(
      id: 'prod_olpers_milk',
      name: 'Olper\'s Full Cream Milk',
      brand: 'Olper\'s',
      categoryId: 'cat_dairy',
      description:
          'UHT-treated pure full cream milk. Rich taste for chai, desserts, and daily nutrition.',
      imageUrl:
          'https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_250ml', label: '250 ml', price: 95),
        ProductUnitOption(id: 'u_1l', label: '1 Litre', price: 340, originalPrice: 360),
        ProductUnitOption(id: 'u_15l', label: '1.5 Litre', price: 495),
      ],
      inStock: true,
      stockCount: 90,
      rating: 4.9,
      reviewCount: 310,
      isFeatured: true,
      isBestSeller: true,
      tags: ['dairy', 'chai', 'milk'],
    ),
    Product(
      id: 'prod_farm_eggs',
      name: 'Farm Fresh Brown Eggs',
      brand: 'Sadiq Poultry',
      categoryId: 'cat_dairy',
      description:
          'Hygienically packed farm fresh eggs, rich in protein for your morning omelette.',
      imageUrl:
          'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_6pcs', label: '6 Eggs', price: 195),
        ProductUnitOption(id: 'u_12pcs', label: '12 Eggs', price: 380, originalPrice: 410),
      ],
      inStock: true,
      stockCount: 45,
      rating: 4.7,
      reviewCount: 128,
      isBestSeller: true,
      tags: ['breakfast', 'protein'],
    ),
    Product(
      id: 'prod_nurpur_butter',
      name: 'Nurpur Salted Butter',
      brand: 'Nurpur',
      categoryId: 'cat_dairy',
      description:
          'Creamy, rich salted butter made from pure Pakistani dairy cream.',
      imageUrl:
          'https://images.unsplash.com/photo-1589985270826-4b7bb135bc9d?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_100g', label: '100g', price: 245),
        ProductUnitOption(id: 'u_200g', label: '200g', price: 470),
      ],
      inStock: true,
      stockCount: 30,
      rating: 4.8,
      reviewCount: 84,
      tags: ['butter', 'breakfast'],
    ),
    Product(
      id: 'prod_dahi_yogurt',
      name: 'Fresh Natural Yogurt (Dahi)',
      brand: 'Prema Dairy',
      categoryId: 'cat_dairy',
      description:
          'Thick, creamy natural yogurt made from 100% pure milk.',
      imageUrl:
          'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_400g', label: '400g', price: 185),
        ProductUnitOption(id: 'u_800g', label: '800g', price: 350),
      ],
      inStock: true,
      stockCount: 25,
      rating: 4.6,
      reviewCount: 53,
      tags: ['dahi', 'dairy'],
    ),

    // 4. Bakery & Breakfast (3)
    Product(
      id: 'prod_dawn_bread',
      name: 'Dawn Milky Bread',
      brand: 'Dawn Bread',
      categoryId: 'cat_bakery',
      description:
          'Soft, freshly baked milky white bread loaf for sandwiches and toast.',
      imageUrl:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_medium', label: 'Medium Loaf', price: 165),
        ProductUnitOption(id: 'u_large', label: 'Large Loaf', price: 225),
      ],
      inStock: true,
      stockCount: 40,
      rating: 4.7,
      reviewCount: 165,
      isBestSeller: true,
      tags: ['bread', 'breakfast'],
    ),
    Product(
      id: 'prod_rusk_cake',
      name: 'Crispy Cake Rusk',
      brand: 'United King',
      categoryId: 'cat_bakery',
      description:
          'Golden baked crispy cake rusks, the classic companion for evening doodh patti.',
      imageUrl:
          'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_300g', label: '300g Pack', price: 320),
      ],
      inStock: true,
      stockCount: 22,
      rating: 4.8,
      reviewCount: 71,
      isRecentlyAdded: true,
      tags: ['chai', 'bakery'],
    ),
    Product(
      id: 'prod_paratha_frozen',
      name: 'Flaky Plain Paratha (5 pcs)',
      brand: 'K&N\'s',
      categoryId: 'cat_bakery',
      description:
          'Ready-to-cook golden flaky parathas. Crisp outside, soft inside in 3 minutes.',
      imageUrl:
          'https://images.unsplash.com/photo-1565557623262-b51c2513a641?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_5pcs', label: '5 pcs (400g)', price: 390, originalPrice: 430),
      ],
      inStock: true,
      stockCount: 18,
      rating: 4.6,
      reviewCount: 49,
      tags: ['breakfast', 'frozen'],
    ),

    // 5. Tea & Beverages (4)
    Product(
      id: 'prod_tapal_danedar',
      name: 'Tapal Danedar Black Tea',
      brand: 'Tapal',
      categoryId: 'cat_tea',
      description:
          'Pakistan\'s favourite rich-aroma danedar black tea for strong, refreshing chai.',
      imageUrl:
          'https://images.unsplash.com/photo-1576092768241-dec231879fc3?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_450g', label: '450g', price: 890, originalPrice: 950),
        ProductUnitOption(id: 'u_900g', label: '900g', price: 1740, originalPrice: 1860),
      ],
      inStock: true,
      stockCount: 55,
      rating: 4.9,
      reviewCount: 280,
      isFeatured: true,
      isBestSeller: true,
      tags: ['chai', 'tea'],
    ),
    Product(
      id: 'prod_lipton_yellow',
      name: 'Lipton Yellow Label Tea',
      brand: 'Lipton',
      categoryId: 'cat_tea',
      description:
          'Sun-ripened tea leaves blended for a bright, smooth cup of tea.',
      imageUrl:
          'https://images.unsplash.com/photo-1594631252845-29fc4cc8cde9?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_450g', label: '450g', price: 870),
      ],
      inStock: true,
      stockCount: 38,
      rating: 4.7,
      reviewCount: 130,
      tags: ['tea', 'chai'],
    ),
    Product(
      id: 'prod_rooh_afza',
      name: 'Rooh Afza Sharbat',
      brand: 'Hamdard',
      categoryId: 'cat_tea',
      description:
          'Iconic refreshing herbal & rose syrup. Serve chilled with water or milk.',
      imageUrl:
          'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_800ml', label: '800 ml', price: 460),
        ProductUnitOption(id: 'u_1500ml', label: '1.5 Litre', price: 840),
      ],
      inStock: true,
      stockCount: 42,
      rating: 4.9,
      reviewCount: 195,
      isFeatured: true,
      tags: ['sharbat', 'summer'],
    ),
    Product(
      id: 'prod_mineral_water',
      name: 'Nestlé Pure Life Water',
      brand: 'Nestlé',
      categoryId: 'cat_tea',
      description:
          'Purified drinking water with balanced minerals for daily hydration.',
      imageUrl:
          'https://images.unsplash.com/photo-1548839140-29a749e1cf4d?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_15l', label: '1.5 Litre', price: 110),
        ProductUnitOption(id: 'u_6pack', label: '6 x 1.5L Pack', price: 630),
      ],
      inStock: true,
      stockCount: 65,
      rating: 4.8,
      reviewCount: 110,
      tags: ['water', 'hydration'],
    ),

    // 6. Pantry & Spices (4)
    Product(
      id: 'prod_basmati_rice',
      name: 'Guard Super Kernel Basmati Rice',
      brand: 'Guard',
      categoryId: 'cat_pantry',
      description:
          'Extra-long grain aged Pakistani Basmati rice with authentic aroma for biryani and pulao.',
      imageUrl:
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_1kg', label: '1 kg', price: 460),
        ProductUnitOption(id: 'u_5kg', label: '5 kg', price: 2150, originalPrice: 2350),
      ],
      inStock: true,
      stockCount: 40,
      rating: 4.9,
      reviewCount: 204,
      isFeatured: true,
      isBestSeller: true,
      tags: ['rice', 'biryani', 'rashan'],
    ),
    Product(
      id: 'prod_dalda_oil',
      name: 'Dalda Cooking Oil Pouch',
      brand: 'Dalda',
      categoryId: 'cat_pantry',
      description:
          'Cholesterol-free fortified cooking oil, trusted in Pakistani kitchens for generations.',
      imageUrl:
          'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_1l', label: '1 Litre', price: 540),
        ProductUnitOption(id: 'u_5l', label: '5 Litre', price: 2620, originalPrice: 2750),
      ],
      inStock: true,
      stockCount: 50,
      rating: 4.8,
      reviewCount: 175,
      isBestSeller: true,
      tags: ['oil', 'rashan'],
    ),
    Product(
      id: 'prod_shan_biryani',
      name: 'Shan Bombay Biryani Masala',
      brand: 'Shan Foods',
      categoryId: 'cat_pantry',
      description:
          'Authentic spice blend for rich, aromatic Karachi-style Bombay Biryani.',
      imageUrl:
          'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_60g', label: '60g Box', price: 130),
        ProductUnitOption(id: 'u_twin', label: 'Twin Pack (120g)', price: 245),
      ],
      inStock: true,
      stockCount: 70,
      rating: 4.9,
      reviewCount: 240,
      tags: ['spices', 'biryani', 'shan'],
    ),
    Product(
      id: 'prod_chakki_atta',
      name: 'Sunridge Chakki Whole Wheat Atta',
      brand: 'Sunridge',
      categoryId: 'cat_pantry',
      description:
          '100% stone-ground whole wheat flour for soft, nutritious rotis and chapatis.',
      imageUrl:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_5kg', label: '5 kg', price: 780),
        ProductUnitOption(id: 'u_10kg', label: '10 kg', price: 1520, originalPrice: 1600),
      ],
      inStock: false,
      stockCount: 0,
      rating: 4.7,
      reviewCount: 92,
      tags: ['atta', 'rashan'],
    ),

    // 7. Snacks & Sweets (3)
    Product(
      id: 'prod_lays_masala',
      name: 'Lay\'s Classic Masala Chips',
      brand: 'Lay\'s',
      categoryId: 'cat_snacks',
      description:
          'Crispy potato chips seasoned with tangy Pakistani masala spices.',
      imageUrl:
          'https://images.unsplash.com/photo-1566478989037-eec170784d0b?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_65g', label: '65g Party Pack', price: 100),
      ],
      inStock: true,
      stockCount: 85,
      rating: 4.6,
      reviewCount: 154,
      tags: ['chips', 'snacks'],
    ),
    Product(
      id: 'prod_sooper_biscuits',
      name: 'Peek Freans Sooper Biscuits',
      brand: 'Peek Freans',
      categoryId: 'cat_snacks',
      description:
          'Pakistan\'s beloved egg & milk biscuits, baked to golden perfection.',
      imageUrl:
          'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_family', label: 'Family Pack (216g)', price: 180),
      ],
      inStock: true,
      stockCount: 60,
      rating: 4.8,
      reviewCount: 188,
      isBestSeller: true,
      tags: ['biscuits', 'chai'],
    ),
    Product(
      id: 'prod_gulab_jamun',
      name: 'Laziza Gulab Jamun Mix',
      brand: 'Laziza',
      categoryId: 'cat_snacks',
      description:
          'Easy-to-prepare traditional Pakistani gulab jamun dessert mix.',
      imageUrl:
          'https://images.unsplash.com/photo-1589119908995-c6837fa14848?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_250g', label: '250g Box', price: 260),
      ],
      inStock: true,
      stockCount: 24,
      rating: 4.5,
      reviewCount: 37,
      isRecentlyAdded: true,
      tags: ['dessert', 'mithai'],
    ),

    // 8. Household Essentials (3)
    Product(
      id: 'prod_surf_excel',
      name: 'Surf Excel Matic Washing Powder',
      brand: 'Surf Excel',
      categoryId: 'cat_household',
      description:
          'Powerful stain-removal detergent powder formulated for tough everyday stains.',
      imageUrl:
          'https://images.unsplash.com/photo-1585421514738-01798e348b17?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_1kg', label: '1 kg', price: 620, originalPrice: 680),
        ProductUnitOption(id: 'u_2kg', label: '2 kg', price: 1190),
      ],
      inStock: true,
      stockCount: 32,
      rating: 4.8,
      reviewCount: 118,
      isFeatured: true,
      tags: ['laundry', 'household'],
    ),
    Product(
      id: 'prod_lemon_max',
      name: 'Lemon Max Dishwash Liquid',
      brand: 'Lemon Max',
      categoryId: 'cat_household',
      description:
          'Concentrated lemon-power dishwashing liquid that cuts through grease effortlessly.',
      imageUrl:
          'https://images.unsplash.com/photo-1584813470613-5b1c1cad3d69?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_500ml', label: '500 ml', price: 290),
      ],
      inStock: true,
      stockCount: 45,
      rating: 4.7,
      reviewCount: 66,
      tags: ['kitchen', 'cleaning'],
    ),
    Product(
      id: 'prod_rose_petal_tissue',
      name: 'Rose Petal Luxury Facial Tissues',
      brand: 'Rose Petal',
      categoryId: 'cat_household',
      description:
          'Ultra-soft 2-ply facial tissues for home, office, and car.',
      imageUrl:
          'https://images.unsplash.com/photo-1583947215259-38e31be8751f?auto=format&fit=crop&w=600&q=80',
      unitOptions: [
        ProductUnitOption(id: 'u_box', label: '150 Pulls Box', price: 210),
        ProductUnitOption(id: 'u_3pack', label: '3 Boxes Pack', price: 590),
      ],
      inStock: true,
      stockCount: 50,
      rating: 4.6,
      reviewCount: 74,
      tags: ['tissue', 'household'],
    ),
  ];

  static const List<Address> defaultAddresses = [
    Address(
      id: 'addr_karachi_home',
      label: 'Home',
      fullName: 'Ahmed Raza',
      phone: '0300-1234567',
      city: 'Karachi',
      area: 'Gulshan-e-Iqbal',
      streetAddress: 'House 42-B, Block 13-D',
      landmark: 'Near Hassan Square',
      isDefault: true,
    ),
    Address(
      id: 'addr_karachi_office',
      label: 'Office',
      fullName: 'Ahmed Raza',
      phone: '0300-1234567',
      city: 'Karachi',
      area: 'PECHS',
      streetAddress: 'Suite 304, Shahrah-e-Faisal',
      landmark: 'Near Nursery Flyover',
      isDefault: false,
    ),
  ];

  static List<AppNotification> initialNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'notif_welcome',
        title: 'Welcome to DukaanGo!',
        body:
            'Use code WELCOME200 at checkout for Rs. 200 off orders above Rs. 1,200. (Demo in-app notification)',
        type: 'promo',
        timestamp: now.subtract(const Duration(minutes: 15)),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_fresh',
        title: 'Fresh Sindhri Mangoes in Stock',
        body:
            'Grade A Mirpurkhas Sindhri mangoes are now available for 45-minute delivery.',
        type: 'promo',
        timestamp: now.subtract(const Duration(hours: 3)),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_system',
        title: 'Portfolio Prototype Mode',
        body:
            'All orders, COD checkout, and tracking updates are simulated locally on your device.',
        type: 'system',
        timestamp: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];
  }
}
