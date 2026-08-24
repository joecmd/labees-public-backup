import { Category, CategoryModel } from '@/entities/category.entity';
import logger from '@/lib/logger';

// const categorySeedData = [
//   // Root categories - Labees focused
//   {
//     slug: 'womens-fashion',
//     content: {
//       en: {
//         name: 'Women\'s Fashion',
//         description: 'Elegant fashion for modern women including abayas, dresses, and accessories'
//       },
//       ar: {
//         name: 'أزياء نسائية',
//         description: 'أزياء أنيقة للمرأة العصرية تشمل العباءات والفساتين والإكسسوارات'
//       },
//     },
//     parent: null,
//     isActive: true,
//     sortOrder: 1,
//   },
//   {
//     slug: 'traditional-wear',
//     content: {
//       en: {
//         name: 'Traditional Wear',
//         description: 'Authentic traditional clothing and cultural attire'
//       },
//       ar: {
//         name: 'الملابس التراثية',
//         description: 'الملابس التراثية الأصيلة والأزياء الثقافية'
//       },
//     },
//     parent: null,
//     isActive: true,
//     sortOrder: 2,
//   },
//   {
//     slug: 'local-brands',
//     content: {
//       en: {
//         name: 'Local Brands',
//         description: 'Discover amazing local brands and support local businesses'
//       },
//       ar: {
//         name: 'العلامات التجارية المحلية',
//         description: 'اكتشف العلامات التجارية المحلية الرائعة وادعم الأعمال المحلية'
//       },
//     },
//     parent: null,
//     isActive: true,
//     sortOrder: 3,
//   },
//   {
//     slug: 'beauty-accessories',
//     content: {
//       en: {
//         name: 'Beauty & Accessories',
//         description: 'Beauty products, cosmetics, jewelry, and fashion accessories'
//       },
//       ar: {
//         name: 'الجمال والإكسسوارات',
//         description: 'منتجات الجمال ومستحضرات التجميل والمجوهرات وإكسسوارات الموضة'
//       },
//     },
//     parent: null,
//     isActive: true,
//     sortOrder: 4,
//   },
//   {
//     slug: 'bazaar-market',
//     content: {
//       en: {
//         name: 'Bazaar Market',
//         description: 'Traditional bazaar items, handicrafts, and unique finds'
//       },
//       ar: {
//         name: 'السوق الشعبي',
//         description: 'أغراض السوق الشعبي والحرف اليدوية والقطع الفريدة'
//       },
//     },
//     parent: null,
//     isActive: true,
//     sortOrder: 5,
//   },
// ];

// const subcategorySeedData = [
//   // Women's Fashion subcategories
//   {
//     slug: 'abayas',
//     content: {
//       en: {
//         name: 'Abayas',
//         description: 'Elegant and modern abayas in various styles and colors'
//       },
//       ar: {
//         name: 'عباءات',
//         description: 'عباءات أنيقة وعصرية بأساليب وألوان متنوعة'
//       },
//     },
//     parentSlug: 'womens-fashion',
//     isActive: true,
//     sortOrder: 1,
//   },
//   {
//     slug: 'hijabs-scarves',
//     content: {
//       en: {
//         name: 'Hijabs & Scarves',
//         description: 'Beautiful hijabs, scarves, and head coverings'
//       },
//       ar: {
//         name: 'حجابات وأوشحة',
//         description: 'حجابات وأوشحة وأغطية رأس جميلة'
//       },
//     },
//     parentSlug: 'womens-fashion',
//     isActive: true,
//     sortOrder: 2,
//   },
//   {
//     slug: 'modest-dresses',
//     content: {
//       en: {
//         name: 'Modest Dresses',
//         description: 'Elegant modest dresses for all occasions'
//       },
//       ar: {
//         name: 'فساتين محتشمة',
//         description: 'فساتين محتشمة أنيقة لجميع المناسبات'
//       },
//     },
//     parentSlug: 'womens-fashion',
//     isActive: true,
//     sortOrder: 3,
//   },
//   // Traditional Wear subcategories
//   {
//     slug: 'thobes',
//     content: {
//       en: {
//         name: 'Thobes',
//         description: 'Traditional thobes and long robes'
//       },
//       ar: {
//         name: 'ثياب',
//         description: 'الثياب التراثية والأرديه الطويلة'
//       },
//     },
//     parentSlug: 'traditional-wear',
//     isActive: true,
//     sortOrder: 1,
//   },
//   {
//     slug: 'cultural-attire',
//     content: {
//       en: {
//         name: 'Cultural Attire',
//         description: 'Traditional cultural clothing and ceremonial wear'
//       },
//       ar: {
//         name: 'الأزياء الثقافية',
//         description: 'الملابس الثقافية التراثية وملابس المراسم'
//       },
//     },
//     parentSlug: 'traditional-wear',
//     isActive: true,
//     sortOrder: 2,
//   },
//   // Local Brands subcategories
//   {
//     slug: 'emerging-designers',
//     content: {
//       en: {
//         name: 'Emerging Designers',
//         description: 'Discover talented local fashion designers and their collections'
//       },
//       ar: {
//         name: 'المصممون الناشئون',
//         description: 'اكتشف مصممي الأزياء المحليين الموهوبين ومجموعاتهم'
//       },
//     },
//     parentSlug: 'local-brands',
//     isActive: true,
//     sortOrder: 1,
//   },
//   {
//     slug: 'artisan-crafts',
//     content: {
//       en: {
//         name: 'Artisan Crafts',
//         description: 'Handmade crafts and products by local artisans'
//       },
//       ar: {
//         name: 'الحرف اليدوية',
//         description: 'الحرف والمنتجات المصنوعة يدوياً من قبل الحرفيين المحليين'
//       },
//     },
//     parentSlug: 'local-brands',
//     isActive: true,
//     sortOrder: 2,
//   },
//   // Beauty & Accessories subcategories
//   {
//     slug: 'jewelry',
//     content: {
//       en: {
//         name: 'Jewelry',
//         description: 'Fine jewelry, traditional pieces, and fashion accessories'
//       },
//       ar: {
//         name: 'مجوهرات',
//         description: 'المجوهرات الفاخرة والقطع التراثية وإكسسوارات الموضة'
//       },
//     },
//     parentSlug: 'beauty-accessories',
//     isActive: true,
//     sortOrder: 1,
//   },
//   {
//     slug: 'handbags-purses',
//     content: {
//       en: {
//         name: 'Handbags & Purses',
//         description: 'Stylish handbags, purses, and clutches'
//       },
//       ar: {
//         name: 'حقائب يد ومحافظ',
//         description: 'حقائب يد أنيقة ومحافظ وحقائب صغيرة'
//       },
//     },
//     parentSlug: 'beauty-accessories',
//     isActive: true,
//     sortOrder: 2,
//   },
//   // Bazaar Market subcategories
//   {
//     slug: 'spices-herbs',
//     content: {
//       en: {
//         name: 'Spices & Herbs',
//         description: 'Fresh spices, herbs, and traditional seasonings'
//       },
//       ar: {
//         name: 'بهارات وأعشاب',
//         description: 'بهارات وأعشاب طازجة وتوابل تراثية'
//       },
//     },
//     parentSlug: 'bazaar-market',
//     isActive: true,
//     sortOrder: 1,
//   },
//   {
//     slug: 'home-decor',
//     content: {
//       en: {
//         name: 'Home Decor',
//         description: 'Traditional and modern home decoration items'
//       },
//       ar: {
//         name: 'ديكور المنزل',
//         description: 'قطع ديكور منزلي تراثية وعصرية'
//       },
//     },
//     parentSlug: 'bazaar-market',
//     isActive: true,
//     sortOrder: 2,
//   },
// ];
// ---------- ROOT CATEGORIES (12) ----------
export const categorySeedData = [
  { slug: 'women', content: { en: { name: 'Women', description: 'Clothing and fashion for women' }, ar: { name: 'نساء', description: 'ملابس وأزياء نسائية' } }, parent: null, isActive: true, sortOrder: 10 },
  { slug: 'men', content: { en: { name: 'Men', description: 'Clothing and fashion for men' }, ar: { name: 'رجال', description: 'ملابس وأزياء رجالية' } }, parent: null, isActive: true, sortOrder: 20 },
  { slug: 'kids', content: { en: { name: 'Kids', description: 'Clothing for girls and boys' }, ar: { name: 'أطفال', description: 'ملابس للبنات والأولاد' } }, parent: null, isActive: true, sortOrder: 30 },
  { slug: 'accessories', content: { en: { name: 'Accessories', description: 'Bags, hats, socks and more' }, ar: { name: 'إكسسوارات', description: 'حقائب، قبعات، جوارب والمزيد' } }, parent: null, isActive: true, sortOrder: 40 },
  { slug: 'fine-jewelry', content: { en: { name: 'Fine Jewelry', description: 'Rings, necklaces, earrings and bracelets' }, ar: { name: 'مجوهرات فاخرة', description: 'خواتم، عقود، أقراط وأساور' } }, parent: null, isActive: true, sortOrder: 50 },
  { slug: 'footwear', content: { en: { name: 'Footwear', description: 'Sneakers, sandals and formal shoes' }, ar: { name: 'أحذية', description: 'سنيكرز، صنادل وأحذية رسمية' } }, parent: null, isActive: true, sortOrder: 60 },
  { slug: 'beauty', content: { en: { name: 'Beauty', description: 'Skincare, body and hair care' }, ar: { name: 'الجمال', description: 'العناية بالبشرة والجسم والشعر' } }, parent: null, isActive: true, sortOrder: 70 },
];

const sub = (
  slug: string,
  en: string,
  ar: string,
  parentSlug: string,
  sortOrder: number
) => ({
  slug,
  content: { en: { name: en, description: en }, ar: { name: ar, description: ar } },
  parentSlug,
  isActive: true,
  sortOrder,
});

export const subcategorySeedData = [
  // Women
  sub('women-swimwear', 'Swimwear', 'ملابس سباحة', 'women', 20),
  sub('women-outerwear', 'Outerwear', 'ملابس خارجية', 'women', 30),
  sub('women-shawls', 'Shawls', 'شالات', 'women', 40),
  sub('women-kaftans', 'Kaftans', 'قفطان', 'women', 50),
  sub('women-tops', 'Tops', 'بلوزات', 'women', 60),
  sub('women-dresses', 'Dresses', 'فساتين', 'women', 70),
  sub('women-abayas', 'Abayas', 'عباءات', 'women', 80),
  sub('women-coords', 'Co-ords', 'أطقم منسقة', 'women', 90),
  sub('women-bottoms', 'Bottoms', 'بناطيل', 'women', 100),
  sub('women-activewear', 'Activewear', 'ملابس رياضية', 'women', 110),

  // Men
  sub('men-tops', 'Tops', 'بلوزات', 'men', 20),
  sub('men-outerwear', 'Outerwear', 'ملابس خارجية', 'men', 30),
  sub('men-activewear', 'Activewear', 'ملابس رياضية', 'men', 40),

  // Kids
  sub('kids-girls', 'Girls', 'بنات', 'kids', 10),
  sub('kids-girls-dresses', 'Girls Dresses', 'فساتين بنات', 'kids', 20),
  sub('kids-girls-coords', 'Girls Co-ords', 'أطقم بنات', 'kids', 30),
  sub('kids-boys', 'Boys', 'أولاد', 'kids', 40),
  sub('kids-boys-coords', 'Boys Co-ords', 'أطقم أولاد', 'kids', 50),

  // Accessories
  sub('acc-socks', 'Socks', 'جوارب', 'accessories', 20),
  sub('acc-necklaces', 'Necklaces', 'عقود', 'accessories', 30),
  sub('acc-crystal-stones', 'Crystal-Stones', 'أحجار كريستال', 'accessories', 40),
  sub('acc-hats', 'Hats', 'قبعات', 'accessories', 50),
  sub('acc-bags', 'Bags', 'حقائب', 'accessories', 60),
  sub('acc-earrings', 'Earrings', 'أقراط', 'accessories', 70),
  sub('acc-scarves', 'Scarves', 'أوشحة', 'accessories', 80),
  sub('acc-bracelets', 'Bracelets', 'أساور', 'accessories', 90),

  // Fine Jewelry
  sub('fj-rings', 'Fine-Rings', 'خواتم فاخرة', 'fine-jewelry', 20),
  sub('fj-necklaces', 'Fine-Necklaces', 'عقود فاخرة', 'fine-jewelry', 30),
  sub('fj-earrings', 'Fine-Earrings', 'أقراط فاخرة', 'fine-jewelry', 40),
  sub('fj-bracelets', 'Fine-Bracelets', 'أساور فاخرة', 'fine-jewelry', 50),

  // Footwear
  sub('fw-sneakers', 'Sneakers', 'سنيكرز', 'footwear', 20),
  sub('fw-sandals', 'Sandals', 'صنادل', 'footwear', 30),
  sub('fw-formal', 'Formal', 'أحذية رسمية', 'footwear', 40),

  // Beauty
  sub('beauty-body', 'Body', 'الجسم', 'beauty', 20),
  sub('beauty-hair', 'Hair', 'الشعر', 'beauty', 30),
  sub('beauty-face', 'Face', 'الوجه', 'beauty', 40),
];
export async function seedCategories(): Promise<void> {
  try {
    // Check if categories already exist
    const existingCategories = await CategoryModel.countDocuments();
    if (existingCategories > 0) {
      logger.info('Categories already exist, skipping seeding');
      return;
    }

    logger.info('Seeding categories...');

    // First, create root categories
    const createdRootCategories = new Map<string, Category>();

    // Pexels image per root category (light w=800). Full https:// URLs pass
    // through the mobile ImageHelper unchanged.
    const catPx = (id: number): string =>
      `https://images.pexels.com/photos/${id}/pexels-photo-${id}.jpeg?auto=compress&cs=tinysrgb&w=800`;
    // Images per slug (roots + subcategories). Missing slugs fall back to null.
    const categoryImages: Record<string, string> = {
      // Roots
      women: catPx(972995),
      men: catPx(1043474),
      kids: catPx(3661193),
      accessories: catPx(1152077),
      'fine-jewelry': catPx(248077),
      footwear: catPx(267320),
      beauty: catPx(2536965),
      // Women subs
      'women-swimwear': catPx(1509582),
      'women-outerwear': catPx(7691234),
      'women-shawls': catPx(6069552),
      'women-kaftans': catPx(8801098),
      'women-tops': catPx(2065195),
      'women-dresses': catPx(985635),
      'women-abayas': catPx(7147458),
      'women-coords': catPx(6311392),
      'women-bottoms': catPx(1082529),
      'women-activewear': catPx(6740754),
      // Men subs
      'men-tops': catPx(996329),
      'men-outerwear': catPx(1183266),
      'men-activewear': catPx(841130),
      // Kids subs
      'kids-girls': catPx(3661193),
      'kids-girls-dresses': catPx(5905857),
      'kids-girls-coords': catPx(6069098),
      'kids-boys': catPx(35537),
      'kids-boys-coords': catPx(1620760),
      // Accessories subs
      'acc-socks': catPx(5765829),
      'acc-necklaces': catPx(1454171),
      'acc-crystal-stones': catPx(1616403),
      'acc-hats': catPx(1124465),
      'acc-bags': catPx(1204464),
      'acc-earrings': catPx(1191531),
      'acc-scarves': catPx(45055),
      'acc-bracelets': catPx(1191536),
      // Fine Jewelry subs
      'fj-rings': catPx(1191531),
      'fj-necklaces': catPx(1454171),
      'fj-earrings': catPx(10981042),
      'fj-bracelets': catPx(1191536),
      // Footwear subs
      'fw-sneakers': catPx(2529148),
      'fw-sandals': catPx(1032110),
      'fw-formal': catPx(292999),
      // Beauty subs
      'beauty-body': catPx(3735657),
      'beauty-hair': catPx(3993449),
      'beauty-face': catPx(3762879),
    };

    for (const categoryData of categorySeedData) {
      const category = new CategoryModel({
        slug: categoryData.slug,
        content: categoryData.content,
        imageUrl: categoryImages[categoryData.slug] ?? null,
        parent: null,
        level: 0,
        isActive: categoryData.isActive,
        sortOrder: categoryData.sortOrder,
      });

      const savedCategory = await category.save();
      createdRootCategories.set(categoryData.slug, savedCategory);
      logger.info(`Created root category: ${categoryData.slug}`);
    }

    // Then, create subcategories
    for (const subcategoryData of subcategorySeedData) {
      const parentCategory = createdRootCategories.get(
        subcategoryData.parentSlug
      );
      if (!parentCategory) {
        logger.warn(`Parent category not found for: ${subcategoryData.slug}`);
        continue;
      }

      const subcategory = new CategoryModel({
        slug: subcategoryData.slug,
        content: subcategoryData.content,
        imageUrl: categoryImages[subcategoryData.slug] ?? null,
        parent: parentCategory._id,
        level: 1,
        isActive: subcategoryData.isActive,
        sortOrder: subcategoryData.sortOrder,
      });

      await subcategory.save();

      logger.info(
        `Created subcategory: ${subcategoryData.slug} under ${subcategoryData.parentSlug}`
      );
    }

    logger.info('✓ Categories seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed categories: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
