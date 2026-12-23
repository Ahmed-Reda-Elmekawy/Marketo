import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';

/// Bundled catalog used for the demo and as the offline fallback.
class DemoCatalogDataSource {
  const DemoCatalogDataSource();

  static const List<Category> _categories = <Category>[
    Category(id: 'electronics', nameEn: 'Electronics', nameAr: 'إلكترونيات'),
    Category(id: 'home', nameEn: 'Home', nameAr: 'المنزل'),
    Category(id: 'beauty', nameEn: 'Beauty', nameAr: 'العناية الشخصية'),
    Category(id: 'sports', nameEn: 'Sports', nameAr: 'رياضة'),
  ];

  static const List<Product> _products = <Product>[
    Product(
      id: 'p1',
      imageAsset: 'assets/products/p1.jpg',
      categoryId: 'electronics',
      nameEn: 'Wireless Earbuds Pro',
      nameAr: 'سماعات بلوتوث برو',
      descriptionEn: 'Bluetooth 5.3 earbuds with noise cancelling and a '
          'charging case that lasts up to 30 hours.',
      descriptionAr: 'سماعات بلوتوث 5.3 بخاصية عزل الضوضاء وعلبة شحن '
          'بتكفي لحد 30 ساعة.',
      price: 1299,
      oldPrice: 1699,
      emoji: '🎧',
      rating: 4.7,
      unitEn: 'Black',
      unitAr: 'أسود',
    ),
    Product(
      id: 'p2',
      imageAsset: 'assets/products/p2.jpg',
      categoryId: 'electronics',
      nameEn: 'Smart Watch Series 6',
      nameAr: 'ساعة ذكية سيريس 6',
      descriptionEn: 'Fitness and sleep tracking, heart-rate sensor and a '
          '1.9 inch AMOLED display with 10 days of battery.',
      descriptionAr: 'متابعة الرياضة والنوم وحساس نبض، شاشة AMOLED 1.9 بوصة '
          'وبطارية 10 أيام.',
      price: 2450,
      emoji: '⌚',
      rating: 4.5,
      unitEn: 'Black',
      unitAr: 'أسود',
    ),
    Product(
      id: 'p3',
      imageAsset: 'assets/products/p3.jpg',
      categoryId: 'home',
      nameEn: 'Air Fryer 5L',
      nameAr: 'قلاية هوائية 5 لتر',
      descriptionEn: 'Oil-free frying with 8 preset programs and a '
          'dishwasher-safe basket.',
      descriptionAr: 'قلي بدون زيت بـ8 برامج جاهزة وسلة تتحمل غسيل الجلاية.',
      price: 3200,
      oldPrice: 3900,
      emoji: '🍟',
      rating: 4.6,
      unitEn: '5 Liters',
      unitAr: '5 لتر',
    ),
    Product(
      id: 'p4',
      imageAsset: 'assets/products/p4.jpg',
      categoryId: 'home',
      nameEn: 'Cotton Bed Sheet Set',
      nameAr: 'طقم ملاءات قطن',
      descriptionEn: 'Sateen cotton set for a king bed: one sheet, one '
          'fitted sheet and two pillowcases.',
      descriptionAr: 'طقم قطن ساتان لمقاس كينج: ملاءة وشرشف وكيسين مخدة.',
      price: 950,
      emoji: '🛏️',
      rating: 4.4,
      unitEn: 'King',
      unitAr: 'كينج',
    ),
    Product(
      id: 'p5',
      imageAsset: 'assets/products/p5.jpg',
      categoryId: 'beauty',
      nameEn: 'Vitamin C Serum',
      nameAr: 'سيروم فيتامين سي',
      descriptionEn: '30 ml brightening serum with 15 percent vitamin C and '
          'hyaluronic acid.',
      descriptionAr: 'سيروم منور 30 مل بفيتامين سي 15% وحمض الهيالورونيك.',
      price: 540,
      emoji: '🧴',
      rating: 4.8,
      unitEn: '30 ml',
      unitAr: '30 مل',
    ),
    Product(
      id: 'p6',
      imageAsset: 'assets/products/p6.jpg',
      categoryId: 'beauty',
      nameEn: 'Hair Dryer 2200W',
      nameAr: 'سشوار شعر 2200 وات',
      descriptionEn: 'Ionic hair dryer with three heat settings and a '
          'cool-shot button.',
      descriptionAr: 'سشوار أيوني بثلاث درجات حرارة وزرار هواء بارد.',
      price: 1150,
      oldPrice: 1400,
      emoji: '💨',
      rating: 4.3,
      unitEn: '2200W',
      unitAr: '2200 وات',
    ),
    Product(
      id: 'p7',
      imageAsset: 'assets/products/p7.jpg',
      categoryId: 'sports',
      nameEn: 'Yoga Mat 6mm',
      nameAr: 'مات يوجا 6 مم',
      descriptionEn: 'Non-slip TPE mat with a carry strap, 183 x 61 cm.',
      descriptionAr: 'مات TPE مانع للانزلاق بحزام حمل، 183 × 61 سم.',
      price: 420,
      emoji: '🧘',
      rating: 4.6,
      unitEn: '6 mm',
      unitAr: '6 مم',
    ),
    Product(
      id: 'p8',
      imageAsset: 'assets/products/p8.jpg',
      categoryId: 'sports',
      nameEn: 'Adjustable Dumbbell 20kg',
      nameAr: 'دامبل قابل للتعديل 20 كجم',
      descriptionEn: 'Quick-change dumbbell from 2 to 20 kg, steel plates '
          'with a non-slip handle.',
      descriptionAr: 'دامبل سريع التعديل من 2 لـ20 كجم بأقراص ستيل ومقبض '
          'مانع للانزلاق.',
      price: 2900,
      emoji: '🏋️',
      rating: 4.7,
      unitEn: '20 kg',
      unitAr: '20 كجم',
    ),
    Product(
      id: 'p9',
      imageAsset: 'assets/products/p9.jpg',
      categoryId: 'electronics',
      nameEn: 'Power Bank 20000mAh',
      nameAr: 'باور بانك 20000 مللي أمبير',
      descriptionEn: 'Fast-charging power bank with two USB ports and a '
          'USB-C input, charges a phone four times.',
      descriptionAr: 'باور بانك شحن سريع بمنفذين USB ومدخل USB-C، بيشحن '
          'الموبايل أربع مرات.',
      price: 690,
      oldPrice: 850,
      emoji: '🔋',
      rating: 4.5,
      unitEn: '20000 mAh',
      unitAr: '20000 مللي أمبير',
    ),
    Product(
      id: 'p10',
      imageAsset: 'assets/products/p10.jpg',
      categoryId: 'home',
      nameEn: 'Stainless Steel Cookware Set',
      nameAr: 'طقم حلل ستانلس',
      descriptionEn: 'Five-piece stainless steel set with glass lids, works '
          'on gas and induction.',
      descriptionAr: 'طقم خمس قطع ستانلس بأغطية زجاج، يشتغل على البوتاجاز '
          'والإندكشن.',
      price: 1850,
      emoji: '🍳',
      rating: 4.4,
      unitEn: '5 pieces',
      unitAr: '5 قطع',
    ),
    Product(
      id: 'p11',
      imageAsset: 'assets/products/p11.jpg',
      categoryId: 'beauty',
      nameEn: 'Electric Face Cleanser',
      nameAr: 'فرشاة تنظيف الوجه',
      descriptionEn: 'Silicone facial brush with three speeds and a USB '
          'charger, waterproof body.',
      descriptionAr: 'فرشاة سيليكون بثلاث سرعات وشاحن USB وجسم مقاوم للماء.',
      price: 780,
      emoji: '🧼',
      rating: 4.2,
      unitEn: 'USB',
      unitAr: 'USB',
    ),
    Product(
      id: 'p12',
      imageAsset: 'assets/products/p12.jpg',
      categoryId: 'sports',
      nameEn: 'Sports Water Bottle 1L',
      nameAr: 'زجاجة مياه رياضية 1 لتر',
      descriptionEn: 'BPA-free bottle with a time marker and a leak-proof '
          'lid, keeps drinks cold for 12 hours.',
      descriptionAr: 'زجاجة بدون BPA بعلامات وقت وغطاء محكم، بتحفظ البرودة '
          '12 ساعة.',
      price: 260,
      emoji: '🚰',
      rating: 4.5,
      unitEn: '1 Liter',
      unitAr: '1 لتر',
    ),
  ];

  Future<List<Category>> fetchCategories() async => _categories;

  Future<List<Product>> fetchProducts() async => _products;

  Future<Product?> fetchProductById(String id) async {
    for (final Product product in _products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }
}
