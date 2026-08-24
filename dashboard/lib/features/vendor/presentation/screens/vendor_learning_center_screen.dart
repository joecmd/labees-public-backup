import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/features/orders/presentation/screens/vendor_orders_screen.dart';
import 'package:labees_dashboard/features/products/presentation/screens/add_edit_product_screen.dart';
import 'package:labees_dashboard/features/products/presentation/screens/manage_products_screen.dart';
import 'package:labees_dashboard/features/store/presentation/screens/edit_store_profile_screen.dart';
import 'package:labees_dashboard/features/store/presentation/screens/payment_information_screen.dart';

class VendorLearningCenterScreen extends StatefulWidget {
  const VendorLearningCenterScreen({super.key});

  static const String routePath = '/vendor/learning-center';

  @override
  State<VendorLearningCenterScreen> createState() =>
      _VendorLearningCenterScreenState();
}

class _VendorLearningCenterScreenState
    extends State<VendorLearningCenterScreen> {
  bool _arabic = false;

  @override
  Widget build(BuildContext context) {
    final content = _arabic ? _LearningCopy.arabic : _LearningCopy.english;
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: Directionality(
        textDirection: _arabic ? TextDirection.rtl : TextDirection.ltr,
        child: ListView(
          padding: EdgeInsets.fromLTRB(28.w, 24.h, 28.w, 32.h),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        content.title,
                        style: TextStyles.cairo22DarkBlueBold,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        content.subtitle,
                        style: TextStyles.cairo14greyBlueRegular,
                      ),
                    ],
                  ),
                ),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('English')),
                    ButtonSegment(value: true, label: Text('العربية')),
                  ],
                  selected: {_arabic},
                  onSelectionChanged: (value) =>
                      setState(() => _arabic = value.first),
                ),
              ],
            ),
            SizedBox(height: 22.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.mainDarkBlueColor.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, color: AppColors.mainDarkBlueColor),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      content.goal,
                      style: TextStyles.cairo14DarkBlueRegular,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 22.h),
            Text(content.quickStart, style: TextStyles.cairo18DarkBlueBold),
            SizedBox(height: 12.h),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 960
                    ? 3
                    : constraints.maxWidth >= 620
                    ? 2
                    : 1;
                final width =
                    (constraints.maxWidth - ((columns - 1) * 12.w)) / columns;
                final actions = [
                  _LearningAction(
                    number: 1,
                    title: content.steps[0],
                    detail: content.details[0],
                    button: content.buttons[0],
                    route: EditStoreProfileScreen.routePath,
                  ),
                  _LearningAction(
                    number: 2,
                    title: content.steps[1],
                    detail: content.details[1],
                    button: content.buttons[1],
                    route: AddEditProductScreen.routePath,
                  ),
                  _LearningAction(
                    number: 3,
                    title: content.steps[2],
                    detail: content.details[2],
                    button: content.buttons[2],
                    route: ManageProductsScreen.routePath,
                  ),
                  _LearningAction(
                    number: 4,
                    title: content.steps[3],
                    detail: content.details[3],
                    button: content.buttons[3],
                    route: VendorOrdersScreen.routePath,
                  ),
                  _LearningAction(
                    number: 5,
                    title: content.steps[4],
                    detail: content.details[4],
                    button: content.buttons[4],
                    route: PaymentInformationScreen.routePath,
                  ),
                ];
                return Wrap(
                  spacing: 12.w,
                  runSpacing: 12.h,
                  children: actions
                      .map(
                        (action) => SizedBox(
                          width: width,
                          child: _LearningActionCard(action: action),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            SizedBox(height: 24.h),
            Text(content.productCheck, style: TextStyles.cairo18DarkBlueBold),
            SizedBox(height: 10.h),
            _Checklist(items: content.productItems),
            SizedBox(height: 20.h),
            Text(content.orderCheck, style: TextStyles.cairo18DarkBlueBold),
            SizedBox(height: 10.h),
            _Checklist(items: content.orderItems),
            SizedBox(height: 20.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.pendingBadgeBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                content.security,
                style: TextStyles.cairo14DarkBlueBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LearningActionCard extends StatelessWidget {
  const _LearningActionCard({required this.action});

  final _LearningAction action;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: 190.h),
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 17.r,
            backgroundColor: AppColors.mainDarkBlueColor,
            child: Text('${action.number}', style: TextStyles.cairo14WhiteBold),
          ),
          SizedBox(height: 10.h),
          Text(action.title, style: TextStyles.cairo16BlackBold),
          SizedBox(height: 4.h),
          Text(action.detail, style: TextStyles.cairo14greyBlueRegular),
          const Spacer(),
          TextButton.icon(
            onPressed: () => context.go(action.route),
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: Text(action.button),
          ),
        ],
      ),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: AppColors.approvedBadgeText,
                      size: 20.sp,
                    ),
                    SizedBox(width: 9.w),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyles.cairo14DarkBlueRegular,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _LearningAction {
  const _LearningAction({
    required this.number,
    required this.title,
    required this.detail,
    required this.button,
    required this.route,
  });

  final int number;
  final String title;
  final String detail;
  final String button;
  final String route;
}

class _LearningCopy {
  const _LearningCopy({
    required this.title,
    required this.subtitle,
    required this.goal,
    required this.quickStart,
    required this.steps,
    required this.details,
    required this.buttons,
    required this.productCheck,
    required this.productItems,
    required this.orderCheck,
    required this.orderItems,
    required this.security,
  });

  final String title;
  final String subtitle;
  final String goal;
  final String quickStart;
  final List<String> steps;
  final List<String> details;
  final List<String> buttons;
  final String productCheck;
  final List<String> productItems;
  final String orderCheck;
  final List<String> orderItems;
  final String security;

  static const english = _LearningCopy(
    title: 'Vendor Learning Center',
    subtitle: 'A practical path from store setup to the first completed order.',
    goal:
        'Complete the store first, publish accurate products, check orders every day and keep payout information verified.',
    quickStart: 'Quick-start path',
    steps: [
      'Complete your store',
      'Add a genuine product',
      'Check catalog quality',
      'Handle orders',
      'Submit payout details',
    ],
    details: [
      'Add bilingual identity, logo, contacts, location and the correct departments.',
      'Use clear images, exact collection/category, QAR price, stock and delivery time.',
      'Review translations, image order, variants, category and availability.',
      'Verify item, size, color, notes and address before moving the status.',
      'Enter bank details exactly and wait for Labees verification.',
    ],
    buttons: [
      'Manage Store',
      'Add Product',
      'View Products',
      'View Orders',
      'Payout Information',
    ],
    productCheck: 'Before publishing a product',
    productItems: [
      'English and Arabic names/descriptions describe the same item.',
      'Collection and exact category are correct.',
      'Primary image, additional views and color photos match the product.',
      'Current QAR price, offer price, sizes, colors and stock are accurate.',
      'Made-to-order measurements, size guide and delivery promise are clear.',
    ],
    orderCheck: 'Before progressing an order',
    orderItems: [
      'Confirm product, variant, quantity and customer measurement notes.',
      'Prepare only when fulfilment is possible; contact Labees if blocked.',
      'Do not mark delivered or request private payment outside the supported flow.',
    ],
    security:
        'Labees will never ask for your password, bank one-time code, card PIN or CVV. Report suspicious requests immediately.',
  );

  static const arabic = _LearningCopy(
    title: 'مركز تعلم البائع',
    subtitle: 'مسار عملي من إعداد المتجر إلى إتمام أول طلب.',
    goal:
        'أكمل المتجر أولاً، وانشر منتجات دقيقة، وراجع الطلبات يومياً، وحافظ على بيانات التحويل موثقة.',
    quickStart: 'مسار البدء السريع',
    steps: [
      'أكمل بيانات المتجر',
      'أضف منتجاً حقيقياً',
      'راجع جودة الكتالوج',
      'أدر الطلبات',
      'أرسل بيانات التحويل',
    ],
    details: [
      'أضف الهوية باللغتين والشعار والتواصل والموقع والأقسام الصحيحة.',
      'استخدم صوراً واضحة وفئة دقيقة وسعراً بالريال ومخزوناً ومدة توصيل.',
      'راجع الترجمة وترتيب الصور والخيارات والفئة والتوفر.',
      'تحقق من المنتج والمقاس واللون والملاحظات والعنوان قبل تغيير الحالة.',
      'أدخل بيانات البنك بدقة وانتظر تحقق لبيس.',
    ],
    buttons: [
      'إدارة المتجر',
      'إضافة منتج',
      'عرض المنتجات',
      'عرض الطلبات',
      'بيانات التحويل',
    ],
    productCheck: 'قبل نشر المنتج',
    productItems: [
      'الاسم والوصف بالعربية والإنجليزية يصفان المنتج نفسه.',
      'القسم والفئة الدقيقة صحيحان.',
      'الصورة الرئيسية وبقية الصور والألوان مطابقة.',
      'السعر الحالي والعرض والمقاسات والألوان والمخزون دقيقة.',
      'القياسات ودليل المقاس وموعد التوصيل واضحة.',
    ],
    orderCheck: 'قبل نقل حالة الطلب',
    orderItems: [
      'تأكد من المنتج والنوع والكمية وملاحظات قياسات العميل.',
      'ابدأ التجهيز فقط عند القدرة على التنفيذ وتواصل مع لبيس عند التعطل.',
      'لا تسجل التوصيل ولا تطلب دفعاً خاصاً خارج المسار المدعوم.',
    ],
    security:
        'لن تطلب لبيس كلمة المرور أو رمز البنك لمرة واحدة أو PIN أو CVV. أبلغ فوراً عن أي طلب مشبوه.',
  );
}
