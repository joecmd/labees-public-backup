import { BrandModel } from '@/entities/brand.entity';
import { CategoryModel } from '@/entities/category.entity';
import { ProductModel } from '@/entities/product.entity';
import logger from '@/lib/logger';
import { ProductDiscountTypes, ProductSizes } from '@/shared/constants/product';

// Color mapping with hex codes
const colorHexMap: { [key: string]: string } = {
  // Basic Colors
  Black: '#000000',
  White: '#FFFFFF',
  Red: '#FF0000',
  Blue: '#0066CC',
  'Navy Blue': '#001F3F',
  Green: '#008000',
  Yellow: '#FFFF00',
  Orange: '#FFA500',
  Purple: '#800080',
  Pink: '#FFC0CB',
  Brown: '#8B4513',
  Gray: '#808080',
  Grey: '#808080',

  // Fashion Colors
  'Rose Gold': '#E8B4B8',
  'Emerald Green': '#50C878',
  Burgundy: '#800020',
  Champagne: '#F7E7CE',
  Ivory: '#FFFFF0',
  Cream: '#FFFDD0',
  Beige: '#F5F5DC',
  Coral: '#FF7F50',
  Turquoise: '#40E0D0',
  Lavender: '#E6E6FA',
  'Mint Green': '#98FB98',
  'Dusty Rose': '#DCAE96',
  'Sage Green': '#9CAF88',
  Mauve: '#E0B0FF',
  Taupe: '#483C32',

  // Neutrals
  Light: '#F5F5F5',
  Medium: '#D3D3D3',
  Dark: '#2F2F2F',

  // Metallics
  Gold: '#FFD700',
  Silver: '#C0C0C0',
  Bronze: '#CD7F32',
  Copper: '#B87333',

  // Complex Colors
  'Black & Gold': '#000000', // Primary color for multi-color items
  'Midnight Blue': '#191970',
  'Forest Green': '#228B22',
  'Wine Red': '#722F37',
  'Olive Green': '#808000',
  Charcoal: '#36454F',
  'Slate Blue': '#6A5ACD',
  Terracotta: '#E2725B',
};

// Helper function to create color variant with hex
const createColorVariant = (
  colorName: string,
  size: string,
  price: number,
  stock: number,
  imagePaths: string[]
) => ({
  size,
  color: colorName,
  colorHex: colorHexMap[colorName] || '#000000', // Default to black if not found
  price,
  stock,
  imagePaths,
});

// Curated Pexels photos (hotlink-friendly, light w=800 variants) so the app is
// full of real imagery instead of dead /uploads/* paths. The mobile ImageHelper
// passes any https:// URL through unchanged.
const px = (id: number): string =>
  `https://images.pexels.com/photos/${id}/pexels-photo-${id}.jpeg?auto=compress&cs=tinysrgb&w=800`;

// A short, reusable product factory to keep the seed data compact.
const p = (
  enName: string,
  enDesc: string,
  arName: string,
  price: number,
  brandName: string,
  categorySlug: string,
  photoIds: number[],
  colors: string[],
  discount = 0
) => ({
  name: {
    en: { name: enName, description: enDesc },
    ar: { name: arName, description: enDesc },
  },
  description: {
    en: { name: enDesc, description: enDesc },
    ar: { name: enDesc, description: enDesc },
  },
  originalPrice: price,
  discount,
  discountType: ProductDiscountTypes.PERCENTAGE,
  brandName,
  categorySlug,
  imagePaths: photoIds.map(px),
  variants: colors.map((c, i) =>
    createColorVariant(
      c,
      [ProductSizes.S, ProductSizes.M, ProductSizes.L, ProductSizes.XL][i % 4],
      price,
      12 + i * 3,
      [px(photoIds[i % photoIds.length])]
    )
  ),
});

const productSeedData = [
  // ---- Women / Abayas (Elegant Abayas) ----
  p(
    'Classic Black Abaya',
    'Elegant traditional black abaya with a modern cut',
    'عباءة سوداء كلاسيكية',
    299.99,
    'Elegant Abayas',
    'women-abayas',
    [7147458, 8801098],
    ['Black', 'Charcoal'],
    20
  ),
  p(
    'Embroidered Open Abaya',
    'Flowing open abaya with delicate embroidery',
    'عباءة مفتوحة مطرزة',
    379.99,
    'Elegant Abayas',
    'women-abayas',
    [6069552, 8801098],
    ['Beige', 'Taupe'],
    15
  ),
  p(
    'Satin Wrap Abaya',
    'Smooth satin abaya with a wrap belt',
    'عباءة ساتان',
    349.99,
    'Desert Rose',
    'women-abayas',
    [8801098, 7147458],
    ['Navy Blue', 'Black']
  ),

  // ---- Women / Evening dresses (Desert Rose) ----
  p(
    'Premium Silk Dress',
    'Elegant silk dress with a modest silhouette',
    'فستان حرير فاخر',
    399.99,
    'Desert Rose',
    'women-dresses',
    [985635, 1055691],
    ['Burgundy', 'Emerald Green', 'Midnight Blue'],
    20
  ),
  p(
    'Pleated Maxi Dress',
    'Floor-length pleated dress for occasions',
    'فستان ماكسي',
    289.99,
    'Desert Rose',
    'women-dresses',
    [1055691, 985635],
    ['Dusty Rose', 'Champagne']
  ),
  p(
    'Evening Gown',
    'Statement evening gown with fine detailing',
    'فستان سهرة',
    459.99,
    'Elegant Abayas',
    'women-dresses',
    [1381556, 985635],
    ['Wine Red', 'Black'],
    10
  ),

  // ---- Women / Casual (Noor Modest) ----
  p(
    'Everyday Linen Set',
    'Breathable linen co-ord for daily wear',
    'طقم كتان يومي',
    179.99,
    'Noor Modest',
    'women-tops',
    [6311392, 2065195],
    ['Cream', 'Sage Green']
  ),
  p(
    'Relaxed Knit Top',
    'Soft knit top with a relaxed fit',
    'بلوزة تريكو',
    89.99,
    'Noor Modest',
    'women-tops',
    [2065195, 6311392],
    ['Beige', 'Mauve'],
    10
  ),

  // ---- Men / Thobes (Al-Noor Thobes) ----
  p(
    'White Cotton Thobe',
    'Premium white cotton thobe for daily wear',
    'ثوب قطن أبيض',
    149.99,
    'Al-Noor Thobes',
    'men-tops',
    [1043474, 8100784],
    ['White', 'Cream']
  ),
  p(
    'Beige Summer Thobe',
    'Lightweight thobe for warm days',
    'ثوب صيفي',
    159.99,
    'Al-Noor Thobes',
    'men-tops',
    [8100784, 1043474],
    ['Beige', 'Light']
  ),

  // ---- Men / Formal (Al-Noor Thobes) ----
  p(
    'Tailored Blazer',
    'Sharp tailored blazer for formal occasions',
    'بليزر رسمي',
    329.99,
    'Al-Noor Thobes',
    'men-outerwear',
    [1183266, 2955375],
    ['Navy Blue', 'Charcoal'],
    15
  ),
  p(
    'Formal Dress Shirt',
    'Crisp cotton dress shirt',
    'قميص رسمي',
    119.99,
    'Al-Noor Thobes',
    'men-outerwear',
    [2955375, 1183266],
    ['White', 'Slate Blue']
  ),

  // ---- Men / Casual ----
  p(
    'Cotton Polo Shirt',
    'Classic cotton polo for casual days',
    'قميص بولو',
    79.99,
    'Al-Noor Thobes',
    'men-tops',
    [996329, 841130],
    ['Navy Blue', 'White', 'Olive Green'],
    10
  ),
  p(
    'Everyday Chinos',
    'Comfortable stretch chinos',
    'بنطلون شينو',
    109.99,
    'Al-Noor Thobes',
    'men-tops',
    [841130, 996329],
    ['Beige', 'Charcoal']
  ),

  // ---- Kids / Boys (Rimal Kids) ----
  p(
    'Boys Casual T-Shirt',
    'Comfortable cotton t-shirt for active boys',
    'تيشيرت أولاد',
    45.99,
    'Rimal Kids',
    'kids-boys-coords',
    [1620760, 35537],
    ['Blue', 'Red'],
    10
  ),
  p(
    'Boys Co-ord Set',
    'Matching hoodie and joggers set',
    'طقم أولاد',
    79.99,
    'Rimal Kids',
    'kids-boys-coords',
    [35537, 1620760],
    ['Green', 'Gray']
  ),

  // ---- Kids / Girls (Rimal Kids) ----
  p(
    'Girls Party Dress',
    'Pretty party dress with a bow',
    'فستان بنات',
    69.99,
    'Rimal Kids',
    'kids-girls-dresses',
    [5905857, 3661193],
    ['Pink', 'Lavender'],
    15
  ),
  p(
    'Girls Co-ord Set',
    'Soft cotton co-ord for girls',
    'طقم بنات',
    59.99,
    'Rimal Kids',
    'kids-girls-dresses',
    [6069098, 5905857],
    ['Coral', 'Mint Green']
  ),

  // ---- Baby ----
  p(
    'Baby Soft Romper',
    'Gentle cotton romper for newborns',
    'رومبر أطفال',
    39.99,
    'Rimal Kids',
    'kids-girls-coords',
    [1257110, 3933281],
    ['Cream', 'Mint Green']
  ),

  // ---- Modest / Hijabs (Noor Modest) ----
  p(
    'Silk Hijab Collection',
    'Premium silk hijabs in various colours',
    'مجموعة حجابات حرير',
    89.99,
    'Noor Modest',
    'acc-scarves',
    [6069552, 45055],
    ['Rose Gold', 'Emerald Green', 'Navy Blue']
  ),
  p(
    'Everyday Jersey Hijab',
    'Soft stretch jersey hijab',
    'حجاب جيرسي',
    49.99,
    'Noor Modest',
    'acc-scarves',
    [45055, 6069552],
    ['Black', 'Beige', 'Mauve'],
    10
  ),

  // ---- Modest / Sets ----
  p(
    'Layered Modest Set',
    'Elegant layered co-ord outfit',
    'طقم محتشم',
    219.99,
    'Noor Modest',
    'women-coords',
    [6311392, 8801098],
    ['Taupe', 'Sage Green']
  ),

  // ---- Footwear / Sneakers (Yasmin Footwear) ----
  p(
    'Comfort Walk Sneakers',
    'Lightweight sneakers for all-day comfort',
    'حذاء رياضي مريح',
    199.99,
    'Yasmin Footwear',
    'fw-sneakers',
    [2529148, 1598505],
    ['White', 'Black'],
    25
  ),
  p(
    'Retro Court Sneakers',
    'Retro-styled everyday sneakers',
    'سنيكرز كلاسيكي',
    179.99,
    'Yasmin Footwear',
    'fw-sneakers',
    [1598505, 2529148],
    ['Cream', 'Navy Blue']
  ),

  // ---- Footwear / Heels ----
  p(
    'Classic Stiletto Heels',
    'Elegant heels for formal events',
    'حذاء بكعب',
    229.99,
    'Yasmin Footwear',
    'fw-formal',
    [336372, 1445696],
    ['Black', 'Wine Red'],
    10
  ),

  // ---- Footwear / Sandals ----
  p(
    'Summer Strap Sandals',
    'Comfortable strappy summer sandals',
    'صندل صيفي',
    129.99,
    'Yasmin Footwear',
    'fw-sandals',
    [1032110, 267320],
    ['Brown', 'Beige']
  ),

  // ---- Accessories / Jewelry (Najma Collection) ----
  p(
    'Gold Plated Necklace Set',
    'Elegant gold plated necklace with earrings',
    'طقم عقد ذهبي',
    159.99,
    'Najma Collection',
    'fj-necklaces',
    [1454171, 248077],
    ['Gold']
  ),
  p(
    'Crystal Drop Earrings',
    'Sparkling crystal drop earrings',
    'أقراط كريستال',
    99.99,
    'Najma Collection',
    'fj-necklaces',
    [1191531, 10981042],
    ['Silver', 'Rose Gold'],
    10
  ),
  p(
    'Layered Charm Bracelet',
    'Delicate layered charm bracelet',
    'سوار',
    79.99,
    'Najma Collection',
    'fj-necklaces',
    [1191536, 1454171],
    ['Gold', 'Silver']
  ),

  // ---- Accessories / Handbags (Barakah Bags) ----
  p(
    'Leather Crossbody Bag',
    'Handcrafted leather crossbody bag',
    'حقيبة كروس جلد',
    249.99,
    'Barakah Bags',
    'acc-bags',
    [1152077, 1204464],
    ['Brown', 'Black'],
    30
  ),
  p(
    'Structured Tote Bag',
    'Spacious structured tote for everyday',
    'حقيبة توت',
    219.99,
    'Barakah Bags',
    'acc-bags',
    [1204464, 2905238],
    ['Taupe', 'Wine Red']
  ),
  p(
    'Evening Clutch',
    'Compact evening clutch with chain',
    'حقيبة سهرة',
    149.99,
    'Barakah Bags',
    'acc-bags',
    [2905238, 1152077],
    ['Champagne', 'Black']
  ),

  // ---- Beauty / Makeup (Shams Beauty) ----
  p(
    'Natural Glow Foundation',
    'Halal-certified foundation for radiant skin',
    'كريم أساس',
    79.99,
    'Shams Beauty',
    'beauty-face',
    [2533266, 3373716],
    ['Light', 'Medium', 'Dark']
  ),
  p(
    'Vibrant Lipstick Set',
    'Halal-certified lipstick in trending shades',
    'أحمر شفاه',
    49.99,
    'Shams Beauty',
    'beauty-face',
    [2536965, 2533266],
    ['Coral', 'Mauve', 'Wine Red'],
    10
  ),

  // ---- Beauty / Skincare ----
  p(
    'Hydrating Face Serum',
    'Lightweight hydrating serum for glow',
    'سيروم للبشرة',
    89.99,
    'Shams Beauty',
    'beauty-body',
    [3762879, 3735657],
    ['Light']
  ),
  p(
    'Nourishing Body Cream',
    'Rich body cream for soft skin',
    'كريم للجسم',
    59.99,
    'Shams Beauty',
    'beauty-body',
    [3735657, 3762879],
    ['Cream'],
    10
  ),
];

export async function seedProducts(): Promise<void> {
  try {
    // Check if products already exist
    const existingProducts = await ProductModel.countDocuments();
    if (existingProducts > 0) {
      logger.info('Products already exist, skipping seeding');
      return;
    }

    logger.info('Seeding products...');

    // Get all brands and categories for reference
    const brands = await BrandModel.find();
    const categories = await CategoryModel.find();

    if (brands.length === 0) {
      throw new Error('No brands found. Please run brand seeder first.');
    }

    if (categories.length === 0) {
      throw new Error('No categories found. Please run category seeder first.');
    }

    // Create maps for easy lookup
    const brandMap = new Map(
      brands.map(brand => [brand.name.en.name, brand._id])
    );
    const categoryMap = new Map(
      categories.map(category => [category.slug, category._id])
    );

    // Map every category id → its ROOT (level-0) id, so we can assign each
    // brand the root categories its products belong to (the store page reads
    // brand.categories, which must hold level-0 ids).
    const rootOfCategory = new Map<string, string>();
    for (const c of categories) {
      const id = c._id.toString();
      const parent = c.parent ? c.parent.toString() : null;
      rootOfCategory.set(id, parent ?? id); // sub → parent root; root → itself
    }

    // Accumulate brandId → set of root category ids as we create products.
    const brandRoots = new Map<string, Set<string>>();

    // Create products
    for (const productData of productSeedData) {
      const brandId = brandMap.get(productData.brandName);
      const categoryId = categoryMap.get(productData.categorySlug);

      if (!brandId) {
        const productName =
          typeof productData.name === 'string'
            ? productData.name
            : productData.name.en.name;
        logger.warn(
          `Brand not found: ${productData.brandName}, skipping product: ${productName}`
        );
        continue;
      }

      if (!categoryId) {
        const productName =
          typeof productData.name === 'string'
            ? productData.name
            : productData.name.en.name;
        logger.warn(
          `Category not found: ${productData.categorySlug}, skipping product: ${productName}`
        );
        continue;
      }

      const product = new ProductModel({
        name: productData.name,
        description: productData.description,
        originalPrice: productData.originalPrice,
        discount: productData.discount,
        discountType: productData.discountType,
        brand: brandId,
        category: categoryId,
        imagePaths: productData.imagePaths,
        variants: productData.variants,
      });

      await product.save();

      // Record the product's root category under its brand.
      const bId = brandId.toString();
      const rootId = rootOfCategory.get(categoryId.toString());
      if (rootId) {
        if (!brandRoots.has(bId)) brandRoots.set(bId, new Set<string>());
        brandRoots.get(bId)!.add(rootId);
      }

      logger.info(
        `Created product: ${typeof productData.name === 'string' ? productData.name : productData.name.en.name} (Brand: ${productData.brandName}, Category: ${productData.categorySlug})`
      );
    }

    // Assign each brand the root categories of its products so the store page
    // (which reads brand.categories) can list them with product counts.
    for (const [bId, roots] of brandRoots.entries()) {
      await BrandModel.updateOne(
        { _id: bId },
        { $set: { categories: Array.from(roots) } }
      );
      logger.info(`Assigned ${roots.size} categories to brand ${bId}`);
    }

    logger.info('✓ Products seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed products: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
