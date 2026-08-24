import dotenv from 'dotenv';

dotenv.config();

import mongoose from 'mongoose';
import { BrandModel } from '@/entities/brand.entity';
import { CategoryModel } from '@/entities/category.entity';
import { ProductModel } from '@/entities/product.entity';
import { connectDB } from '@/lib/database';

const asset = (name: string) =>
  `/api/v1/files/serve/catalog/pinterest-reference/${name}.webp`;

type ProductReference = {
  images: [string, string];
  category?: string;
  brand?: string;
  variantSizes?: string[];
};

const productReferences: Record<string, ProductReference> = {
  'Classic Black Abaya': { images: ['abaya-02', 'abaya-03'] },
  'Embroidered Open Abaya': { images: ['abaya-01', 'abaya-03'] },
  'Satin Wrap Abaya': { images: ['abaya-05', 'abaya-01'] },
  'Premium Silk Dress': { images: ['dress-01', 'dress-05'] },
  'Pleated Maxi Dress': { images: ['dress-05', 'dress-01'] },
  'Evening Gown': { images: ['dress-03', 'dress-05'] },
  'Everyday Linen Set': {
    images: ['linenset-06', 'linenset-05'],
    category: 'women-coords',
  },
  'Relaxed Knit Top': { images: ['women-04', 'women-06'] },
  'White Cotton Thobe': {
    images: ['thobe-02', 'thobe-01'],
    category: 'men-thobes',
  },
  'Beige Summer Thobe': {
    images: ['beigethobe-01', 'beigethobe-06'],
    category: 'men-thobes',
  },
  'Tailored Blazer': { images: ['menswear-02', 'menswear-06'] },
  'Formal Dress Shirt': {
    images: ['men-07', 'menswear-04'],
    category: 'men-tops',
  },
  'Cotton Polo Shirt': { images: ['polo-01', 'polo-03'] },
  'Everyday Chinos': {
    images: ['chinos-01', 'chinos-02'],
    category: 'men-bottoms',
  },
  'Boys Casual T-Shirt': { images: ['boys-01', 'boys-05'] },
  'Boys Co-ord Set': { images: ['boys-02', 'boys-03'] },
  'Girls Party Dress': { images: ['kids-07', 'kids-05'] },
  'Girls Co-ord Set': {
    images: ['kids-05', 'kids-03'],
    category: 'kids-girls-coords',
  },
  'Baby Soft Romper': { images: ['kids-08', 'kids-06'] },
  'Silk Hijab Collection': { images: ['hijab-01', 'hijab-03'] },
  'Everyday Jersey Hijab': { images: ['hijab-02', 'hijab-05'] },
  'Layered Modest Set': { images: ['women-06', 'women-03'] },
  'Comfort Walk Sneakers': {
    images: ['sneakers-03', 'sneakers-04'],
    variantSizes: ['EU 38', 'EU 39'],
  },
  'Retro Court Sneakers': {
    images: ['sneakers-05', 'sneakers-06'],
    variantSizes: ['EU 40', 'EU 41'],
  },
  'Classic Stiletto Heels': {
    images: ['heels-03', 'heels-05'],
    variantSizes: ['EU 37', 'EU 38'],
  },
  'Summer Strap Sandals': {
    images: ['sandals-03', 'sandals-06'],
    variantSizes: ['EU 36', 'EU 37'],
  },
  'Gold Plated Necklace Set': { images: ['necklace-01', 'necklace-02'] },
  'Crystal Drop Earrings': {
    images: ['earrings-04', 'earrings-05'],
    category: 'fj-earrings',
  },
  'Layered Charm Bracelet': {
    images: ['bracelet-03', 'bracelet-01'],
    category: 'fj-bracelets',
  },
  'Leather Crossbody Bag': { images: ['crossbody-02', 'crossbody-03'] },
  'Structured Tote Bag': { images: ['tote-02', 'tote-04'] },
  'Evening Clutch': { images: ['clutch-02', 'clutch-01'] },
  'Natural Glow Foundation': { images: ['foundation-01', 'foundation-05'] },
  'Vibrant Lipstick Set': { images: ['lipstick-01', 'lipstick-06'] },
  'Hydrating Face Serum': {
    images: ['serum-03', 'serum-04'],
    category: 'beauty-face',
  },
  'Nourishing Body Cream': { images: ['cream-03', 'cream-02'] },
  'Bespoke Abaya': {
    images: ['abaya-03', 'abaya-05'],
    category: 'women-abayas',
    brand: 'Elegant Abayas',
  },
};

const categoryReferences: Record<string, string> = {
  women: 'women-03',
  men: 'men-02',
  kids: 'kids-05',
  accessories: 'handbag-01',
  'fine-jewelry': 'jewelry-02',
  footwear: 'sandals-01',
  beauty: 'beauty-02',
  'women-abayas': 'abaya-02',
  'women-dresses': 'dress-05',
  'women-tops': 'women-04',
  'women-coords': 'women-06',
  'men-thobes': 'thobe-02',
  'men-tops': 'polo-01',
  'men-outerwear': 'menswear-02',
  'men-bottoms': 'chinos-01',
  'kids-girls-dresses': 'kids-07',
  'kids-girls-coords': 'kids-05',
  'kids-boys-coords': 'boys-02',
  'acc-bags': 'handbag-08',
  'acc-scarves': 'hijab-01',
  'fj-necklaces': 'necklace-02',
  'fj-earrings': 'earrings-04',
  'fj-bracelets': 'bracelet-03',
  'fw-sneakers': 'sneakers-05',
  'fw-sandals': 'sandals-03',
  'fw-formal': 'heels-03',
  'beauty-body': 'cream-03',
  'beauty-face': 'foundation-01',
};

const brandReferences = [
  {
    currentName: 'Elegant Abayas',
    image: 'abaya-02',
    descriptor: ['Abayas & Modestwear', 'عباءات وأزياء محتشمة'],
  },
  {
    currentName: 'Desert Rose',
    image: 'dress-01',
    descriptor: ['Dresses & Occasionwear', 'فساتين وأزياء مناسبات'],
  },
  {
    currentName: 'Najma Collection',
    image: 'necklace-02',
    descriptor: ['Jewelry & Accessories', 'مجوهرات وإكسسوارات'],
  },
  {
    currentName: 'Al-Noor Thobes',
    nextName: ['Al-Noor Menswear', 'النور للملابس الرجالية'],
    image: 'thobe-02',
    descriptor: ['Thobes & Menswear', 'ثياب وملابس رجالية'],
  },
  {
    currentName: 'Shams Beauty',
    image: 'beauty-02',
    descriptor: ['Beauty & Skincare', 'الجمال والعناية بالبشرة'],
  },
  {
    currentName: 'Rimal Kids',
    image: 'kids-05',
    descriptor: ['Kidswear', 'ملابس أطفال'],
  },
  {
    currentName: 'Yasmin Footwear',
    image: 'sandals-01',
    descriptor: ['Shoes & Sandals', 'أحذية وصنادل'],
  },
  {
    currentName: 'Barakah Bags',
    image: 'handbag-01',
    descriptor: ['Bags & Leather Goods', 'حقائب ومنتجات جلدية'],
  },
  {
    currentName: 'Noor Modest',
    image: 'hijab-01',
    descriptor: ['Hijabs & Modestwear', 'حجابات وأزياء محتشمة'],
  },
] as const;

async function ensureMenCategory(
  slug: string,
  names: [string, string],
  sortOrder: number
) {
  const men = await CategoryModel.findOne({ slug: 'men' });
  if (!men) throw new Error('Missing root category: men');

  await CategoryModel.updateOne(
    { slug },
    {
      $set: {
        content: {
          en: { name: names[0], description: names[0] },
          ar: { name: names[1], description: names[1] },
        },
        imageUrl: asset(categoryReferences[slug]!),
        parent: men._id,
        level: 1,
        isActive: true,
        sortOrder,
      },
      $setOnInsert: { slug },
    },
    { upsert: true }
  );
}

async function applyCatalog() {
  await connectDB();

  await ensureMenCategory('men-thobes', ['Thobes', 'ثياب'], 50);
  await ensureMenCategory('men-bottoms', ['Bottoms', 'بناطيل'], 60);

  for (const brandReference of brandReferences) {
    const acceptedNames: string[] = [brandReference.currentName];
    if ('nextName' in brandReference)
      acceptedNames.push(brandReference.nextName[0]);
    const brand = await BrandModel.findOne({
      'name.en.name': { $in: acceptedNames },
    });
    if (!brand) throw new Error(`Missing brand: ${brandReference.currentName}`);

    if ('nextName' in brandReference) {
      brand.name.en.name = brandReference.nextName[0];
      brand.name.ar.name = brandReference.nextName[1];
    }
    brand.imageUrl = asset(brandReference.image);
    brand.description = {
      en: {
        name: brandReference.descriptor[0],
        description: brand.name.en.description,
      },
      ar: {
        name: brandReference.descriptor[1],
        description: brand.name.ar.description,
      },
    };
    await brand.save();
  }

  for (const [slug, reference] of Object.entries(categoryReferences)) {
    const result = await CategoryModel.updateOne(
      { slug },
      { $set: { imageUrl: asset(reference) } }
    );
    if (result.matchedCount !== 1) throw new Error(`Missing category: ${slug}`);
  }

  for (const [name, reference] of Object.entries(productReferences)) {
    const product = await ProductModel.findOne({ 'name.en.name': name });
    if (!product) throw new Error(`Missing product: ${name}`);

    const urls = reference.images.map(asset);
    product.imagePaths = urls;
    for (const [index, variant] of (product.variants ?? []).entries()) {
      variant.imagePaths = [urls[0]];
      if (reference.variantSizes?.length) {
        variant.size =
          reference.variantSizes[index % reference.variantSizes.length];
      }
    }

    if (reference.category) {
      const category = await CategoryModel.findOne({
        slug: reference.category,
      });
      if (!category) throw new Error(`Missing category: ${reference.category}`);
      product.category = category._id;
    }

    if (reference.brand) {
      const brand = await BrandModel.findOne({
        'name.en.name': reference.brand,
      });
      if (!brand) throw new Error(`Missing brand: ${reference.brand}`);
      product.brand = brand._id;
    }

    await product.save();
  }

  // Do not advertise an empty home-decor vendor inside a fashion catalogue.
  const emptyHomeBrand = await BrandModel.findOne({
    'name.en.name': 'Zahra Home',
  });
  if (emptyHomeBrand) {
    const productCount = await ProductModel.countDocuments({
      brand: emptyHomeBrand._id,
    });
    if (productCount === 0) await emptyHomeBrand.deleteOne();
  }

  // Rebuild each brand's root-category list after correcting product taxonomy.
  const brands = await BrandModel.find();
  for (const brand of brands) {
    const products = await ProductModel.find({ brand: brand._id }).select(
      'category'
    );
    const roots = new Set<string>();
    for (const product of products) {
      const category = await CategoryModel.findById(product.category);
      if (!category) continue;
      roots.add(String(category.parent ?? category._id));
    }
    brand.categories = [...roots].map(id => new mongoose.Types.ObjectId(id));
    await brand.save();
  }

  const updatedProducts = await ProductModel.countDocuments({
    'name.en.name': { $in: Object.keys(productReferences) },
  });
  console.log(
    `Applied coherent local reference imagery to ${updatedProducts} products, ` +
      `${brandReferences.length} brands, and ${Object.keys(categoryReferences).length} categories.`
  );
  await mongoose.disconnect();
}

applyCatalog().catch(async error => {
  console.error(error);
  await mongoose.disconnect();
  process.exitCode = 1;
});
