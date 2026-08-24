import { BrandModel } from '@/entities/brand.entity';
import { UserModel } from '@/entities/user.entity';
import logger from '@/lib/logger';
import {
  CommissionPlan,
  CommissionRateByPlan,
  CommissionPlanType,
} from '@/shared/constants/commission';
import { UserRoles } from '@/shared/constants';

// Round-robin the four tiers across seeded brands so the admin commission
// table shows varied rates/payouts in testing.
const COMMISSION_TIERS: CommissionPlanType[] = [
  CommissionPlan.TIER_10,
  CommissionPlan.TIER_15,
  CommissionPlan.TIER_20,
  CommissionPlan.TIER_25,
];

const brandSeedData = [
  {
    name: {
      en: {
        name: 'Elegant Abayas',
        description: 'Luxury abayas and modest fashion for the modern woman',
      },
      ar: {
        name: 'عباءات أنيقة',
        description: 'عباءات فاخرة وأزياء محتشمة للمرأة العصرية',
      },
    },
    description: {
      en: {
        name: 'Premium Quality',
        description: 'High-quality fabrics and elegant designs',
      },
      ar: {
        name: 'جودة عالية',
        description: 'أقمشة عالية الجودة وتصاميم أنيقة',
      },
    },
    imageUrl: 'https://images.pexels.com/photos/7147458/pexels-photo-7147458.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
  {
    name: {
      en: {
        name: 'Desert Rose',
        description: 'Traditional and contemporary Middle Eastern fashion',
      },
      ar: {
        name: 'وردة الصحراء',
        description: 'أزياء شرق أوسطية تقليدية وعصرية',
      },
    },
    description: {
      en: {
        name: 'Cultural Fashion',
        description: 'Blending tradition with modern style',
      },
      ar: { name: 'أزياء ثقافية', description: 'مزج التراث مع الطراز الحديث' },
    },
    imageUrl: 'https://images.pexels.com/photos/985635/pexels-photo-985635.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
  {
    name: {
      en: {
        name: 'Najma Collection',
        description: 'Exquisite handcrafted jewelry and accessories',
      },
      ar: {
        name: 'مجموعة نجمة',
        description: 'مجوهرات وإكسسوارات مصنوعة يدوياً بإتقان',
      },
    },
    description: {
      en: {
        name: 'Handcrafted Jewelry',
        description: 'Unique designs made with love',
      },
      ar: { name: 'مجوهرات يدوية', description: 'تصاميم فريدة مصنوعة بحب' },
    },
    imageUrl: 'https://images.pexels.com/photos/248077/pexels-photo-248077.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
  {
    name: {
      en: {
        name: 'Al-Noor Thobes',
        description: 'Premium traditional thobes for men',
      },
      ar: { name: 'ثياب النور', description: 'ثياب تقليدية فاخرة للرجال' },
    },
    description: {
      en: {
        name: 'Traditional Menswear',
        description: 'Authentic and comfortable thobes',
      },
      ar: { name: 'ملابس رجالية تقليدية', description: 'ثياب أصيلة ومريحة' },
    },
    imageUrl: 'https://images.pexels.com/photos/1043474/pexels-photo-1043474.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
  {
    name: {
      en: {
        name: 'Shams Beauty',
        description: 'Natural and halal beauty products',
      },
      ar: { name: 'جمال شمس', description: 'منتجات جمال طبيعية وحلال' },
    },
    description: {
      en: {
        name: 'Natural Beauty',
        description: 'Halal and organic beauty solutions',
      },
      ar: { name: 'جمال طبيعي', description: 'حلول جمال حلال وعضوية' },
    },
    imageUrl: 'https://images.pexels.com/photos/2536965/pexels-photo-2536965.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
  {
    name: {
      en: {
        name: 'Rimal Kids',
        description: 'Stylish and comfortable clothing for children',
      },
      ar: { name: 'رمال كيدز', description: 'ملابس أنيقة ومريحة للأطفال' },
    },
    description: {
      en: {
        name: 'Kids Fashion',
        description: 'Comfortable and fun clothing for kids',
      },
      ar: { name: 'أزياء الأطفال', description: 'ملابس مريحة وممتعة للأطفال' },
    },
    imageUrl: 'https://images.pexels.com/photos/3661193/pexels-photo-3661193.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
  {
    name: {
      en: {
        name: 'Yasmin Footwear',
        description: 'Elegant and comfortable shoes for every occasion',
      },
      ar: {
        name: 'أحذية ياسمين',
        description: 'أحذية أنيقة ومريحة لكل مناسبة',
      },
    },
    description: {
      en: {
        name: 'Quality Footwear',
        description: 'Comfort meets style in every step',
      },
      ar: {
        name: 'أحذية عالية الجودة',
        description: 'الراحة تلتقي بالأناقة في كل خطوة',
      },
    },
    imageUrl: 'https://images.pexels.com/photos/267320/pexels-photo-267320.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
  {
    name: {
      en: {
        name: 'Barakah Bags',
        description: 'Handcrafted leather bags and accessories',
      },
      ar: {
        name: 'حقائب بركة',
        description: 'حقائب جلدية وإكسسوارات مصنوعة يدوياً',
      },
    },
    description: {
      en: {
        name: 'Leather Goods',
        description: 'Premium handcrafted leather products',
      },
      ar: {
        name: 'منتجات جلدية',
        description: 'منتجات جلدية فاخرة مصنوعة يدوياً',
      },
    },
    imageUrl: 'https://images.pexels.com/photos/1152077/pexels-photo-1152077.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
  {
    name: {
      en: {
        name: 'Noor Modest',
        description: 'Stylish hijabs and modest wear essentials',
      },
      ar: {
        name: 'نور المحتشم',
        description: 'حجابات أنيقة وأساسيات الملابس المحتشمة',
      },
    },
    description: {
      en: {
        name: 'Modest Fashion',
        description: 'Elegant and comfortable modest wear',
      },
      ar: { name: 'أزياء محتشمة', description: 'ملابس محتشمة أنيقة ومريحة' },
    },
    imageUrl: 'https://images.pexels.com/photos/6069552/pexels-photo-6069552.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
  {
    name: {
      en: {
        name: 'Zahra Home',
        description: 'Beautiful home decor and lifestyle products',
      },
      ar: {
        name: 'بيت زهرة',
        description: 'منتجات ديكور منزلي جميلة ومنتجات نمط حياة',
      },
    },
    description: {
      en: {
        name: 'Home Decor',
        description: 'Transform your home with beautiful decor',
      },
      ar: { name: 'ديكور منزلي', description: 'حوّل منزلك بديكور جميل' },
    },
    imageUrl: 'https://images.pexels.com/photos/1080721/pexels-photo-1080721.jpeg?auto=compress&cs=tinysrgb&w=800',
  },
];

export async function seedBrands(): Promise<void> {
  try {
    // Check if brands already exist
    const existingBrands = await BrandModel.countDocuments();
    if (existingBrands > 0) {
      logger.info('Brands already exist, skipping seeding');
      return;
    }

    logger.info('Seeding brands...');

    // Find brand owner users first, fall back to admin
    const brandOwners = await UserModel.find({ role: UserRoles.BRAND_OWNER });
    const brandMembers = await UserModel.find({ role: UserRoles.BRAND_MEMBER });
    const adminUser = await UserModel.findOne({ role: UserRoles.ADMIN });

    if (brandOwners.length === 0 && !adminUser) {
      throw new Error(
        'No brand owners or admin user found. Please run vendor/admin seeder first.'
      );
    }

    // Create brands — distribute among owners round-robin
    for (let i = 0; i < brandSeedData.length; i++) {
      const brandData = brandSeedData[i];

      // Pick owner: round-robin across brand owners, fallback to admin
      const owner =
        brandOwners.length > 0
          ? brandOwners[i % brandOwners.length]
          : adminUser!;

      // Build members list: owner + all brand members assigned to this owner
      const memberIds = [owner._id];

      // Distribute brand members: attach each member to roughly half the brands
      for (const member of brandMembers) {
        if (i % 2 === 0 || brandMembers.indexOf(member) % 2 === 0) {
          memberIds.push(member._id);
        }
      }

      const plan = COMMISSION_TIERS[i % COMMISSION_TIERS.length];
      const brand = new BrandModel({
        name: brandData.name,
        description: brandData.description,
        imageUrl: brandData.imageUrl,
        owner: owner._id,
        members: memberIds,
        commissionPlan: plan,
        commissionRate: CommissionRateByPlan[plan],
      });

      await brand.save();
      logger.info(
        `Created brand: ${brandData.name.en.name} (owner: ${owner.email})`
      );
    }

    logger.info('✓ Brands seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed brands: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
