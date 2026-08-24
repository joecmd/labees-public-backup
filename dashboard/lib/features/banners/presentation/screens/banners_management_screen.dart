import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_model.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_request_model.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_target_option_model.dart';
import 'package:labees_dashboard/features/banners/presentation/cubits/banners_cubit.dart';
import 'package:labees_dashboard/features/banners/presentation/cubits/banners_state.dart';
import 'package:labees_dashboard/features/home_sections/presentation/screens/home_sections_management_screen.dart';

class BannersManagementScreen extends StatelessWidget {
  static const String routePath = '/admin/banners';

  const BannersManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: GetIt.instance<BannersCubit>()..loadBanners(),
      child: const _BannersView(),
    );
  }
}

class _BannersView extends StatelessWidget {
  const _BannersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<BannersCubit, BannersState>(
        listenWhen: (_, c) => c is BannersSaved || c is BannersSaveError,
        listener: (ctx, state) {
          if (state is BannersSaved) {
            AppNotifications.showSuccess(ctx, 'Banner saved');
          } else if (state is BannersSaveError) {
            AppNotifications.showError(ctx, state.message);
          }
        },
        builder: (context, state) {
          // Column + Expanded(ListView) — a bounded, web-safe layout (avoids the
          // sliver/selectable-region box-size crash that blanked the screen).
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context),
              Expanded(child: _content(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, BannersState state) {
    if (state is BannersError) {
      return ErrorRetryWidget(
        onRetry: () => context.read<BannersCubit>().loadBanners(),
      );
    }
    if (state is BannersSuccess) {
      final banners = state.banners;
      final storefront = banners
          .where((b) => b.surface == 'storefront')
          .toList();
      final mobile = banners.where((b) => b.surface != 'storefront').toList();
      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
        children: [
          Text('Edit website homepage', style: TextStyles.cairo18DarkBlueBold),
          Gap(4.h),
          Text(
            'Choose a section, preview it, then replace its image, video or text.',
            style: TextStyles.cairo14greyBlueRegular,
          ),
          Gap(14.h),
          ..._storefrontSections.map(
            (section) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: _storefrontSection(context, section, storefront),
            ),
          ),
          Gap(28.h),
          Text(
            'Mobile app home banners',
            style: TextStyles.cairo18DarkBlueBold,
          ),
          Gap(10.h),
          if (mobile.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.offWhiteColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'No mobile banners yet. Use Add Media and choose Mobile app home.',
                style: TextStyles.cairo14greyBlueRegular,
              ),
            )
          else
            ...mobile.map(
              (banner) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _bannerCard(context, banner),
              ),
            ),
        ],
      );
    }
    // initial / loading / saving
    return Center(
      child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor),
    );
  }

  static const List<_StorefrontSection> _storefrontSections = [
    _StorefrontSection(
      title: 'Hero & sale',
      description: 'The first things shoppers see at the top of the homepage.',
      icon: Icons.web_asset_outlined,
      placements: ['hero', 'saleBanner'],
    ),
    _StorefrontSection(
      title: 'Brand story',
      description: 'The editorial story and its three photos.',
      icon: Icons.auto_stories_outlined,
      placements: ['storyPrimary', 'storySecondary', 'storyTertiary'],
    ),
    _StorefrontSection(
      title: 'Latest Drops',
      description: 'The three featured new-arrival cards.',
      icon: Icons.new_releases_outlined,
      placements: [
        'newArrivalPrimary',
        'newArrivalSecondary',
        'newArrivalTertiary',
      ],
    ),
    _StorefrontSection(
      title: 'Shop This Look',
      description: 'The large shoppable-look image or video.',
      icon: Icons.checkroom_outlined,
      placements: ['shopTheLook'],
    ),
    _StorefrontSection(
      title: 'Shop by Collection',
      description: 'Women, men and kids tabs, with three photos in each tab.',
      icon: Icons.collections_outlined,
      placements: [
        'collectionWomen',
        'collectionWomenTwo',
        'collectionWomenThree',
        'collectionMen',
        'collectionMenTwo',
        'collectionMenThree',
        'collectionKids',
        'collectionKidsTwo',
        'collectionKidsThree',
      ],
    ),
    _StorefrontSection(
      title: 'Campaigns',
      description: 'Wide promotional features below the collections.',
      icon: Icons.campaign_outlined,
      placements: ['campaignPrimary', 'campaignSecondary'],
    ),
    _StorefrontSection(
      title: 'Dress Edit & Lookbook',
      description: 'Editorial dress and interactive lookbook sections.',
      icon: Icons.photo_library_outlined,
      placements: [
        'dressPrimary',
        'dressSecondary',
        'lookbookPrimary',
        'lookbookSecondary',
      ],
    ),
    _StorefrontSection(
      title: 'Reviews & Stories',
      description: 'Customer quotes and Labees Stories article cards.',
      icon: Icons.rate_review_outlined,
      placements: [
        'testimonialOne',
        'testimonialTwo',
        'testimonialThree',
        'journalOne',
        'journalTwo',
        'journalThree',
        'journalFour',
      ],
    ),
  ];

  Widget _storefrontSection(
    BuildContext context,
    _StorefrontSection section,
    List<BannerModel> storefront,
  ) {
    final customized = section.placements.where((placement) {
      return storefront.any((banner) => banner.placement == placement);
    }).length;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.2),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.mainDarkBlueColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(section.icon, color: AppColors.mainDarkBlueColor),
        ),
        title: Text(section.title, style: TextStyles.cairo16BlackMedium),
        subtitle: Text(
          '${section.description}  $customized of ${section.placements.length} customized',
          style: TextStyles.cairo14greyBlueRegular,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          if (section.placements.contains('shopTheLook'))
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.mainDarkBlueColor.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.mainDarkBlueColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This page controls the video on the left. The two products on the right are managed in Homepage Products & Brands.',
                      style: TextStyles.cairo14greyBlueRegular,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        context.go(HomeSectionsManagementScreen.routePath),
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: const Text('Manage products'),
                  ),
                ],
              ),
            ),
          ...section.placements.map((placement) {
            final matches = storefront
                .where((banner) => banner.placement == placement)
                .toList();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _placementSlot(
                context,
                placement,
                _BannerFormDialogState._storefrontPlacements[placement]!,
                matches,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Storefront & App Media',
                style: TextStyles.cairo22DarkBlueBold,
              ),
              Text(
                'Control mobile banners and every major storefront image or video.',
                style: TextStyles.cairo14greyBlueRegular,
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 190.w,
                child: OutlinedButton.icon(
                  onPressed: () => context.go(
                    HomeSectionsManagementScreen.routePath,
                  ),
                  icon: const Icon(Icons.storefront_outlined),
                  label: const Text('Products & Brands'),
                ),
              ),
              Gap(12.w),
              // Bounded width — AppTextButton has minimumSize width=infinity,
              // which crashes layout when the parent isn't width-bounded.
              SizedBox(
                width: 160.w,
                child: AppTextButton(
                  text: 'Add Media',
                  onPressed: () => _openForm(context),
                  textStyle: TextStyles.cairo14WhiteBold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bannerCard(BuildContext context, BannerModel b) {
    final target = (b.entityType == null || b.entityType!.isEmpty)
        ? 'No target'
        : '${b.entityType} → ${b.entityId ?? ''}';
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.2),
        ),
      ),
      padding: EdgeInsets.all(12.w),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: b.mediaType == 'video'
                ? Container(
                    width: 120.w,
                    height: 60.h,
                    color: AppColors.mainDarkBlueColor,
                    child: const Icon(
                      Icons.play_circle_fill,
                      color: Colors.white,
                    ),
                  )
                : CachedNetworkImage(
                    imageUrl: b.imageUrl,
                    width: 120.w,
                    height: 60.h,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      width: 120.w,
                      height: 60.h,
                      color: AppColors.greyBlueColor,
                      child: const Icon(
                        Icons.broken_image,
                        color: Colors.white,
                      ),
                    ),
                  ),
          ),
          Gap(16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${b.surface == 'storefront' ? 'Storefront' : 'Mobile app'} · ${b.placement}',
                  style: TextStyles.cairo16BlackMedium,
                ),
                Gap(4.h),
                Text(
                  '${b.mediaType} · Order ${b.order} · $target',
                  style: TextStyles.cairo14greyBlueRegular,
                ),
                if (b.title?.isNotEmpty == true) ...[
                  Gap(2.h),
                  Text(b.title!, style: TextStyles.cairo14greyBlueRegular),
                ],
              ],
            ),
          ),
          // Active toggle
          Switch(
            value: b.isActive,
            activeThumbColor: AppColors.mainDarkBlueColor,
            onChanged: (v) => context.read<BannersCubit>().updateBanner(
              b.id,
              BannerRequestModel(
                imageUrl: b.imageUrl,
                surface: b.surface,
                mediaType: b.mediaType,
                placement: b.placement,
                title: b.title,
                subtitle: b.subtitle,
                buttonLabel: b.buttonLabel,
                linkUrl: b.linkUrl,
                entityType: b.entityType,
                entityId: b.entityId,
                isActive: v,
                order: b.order,
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit, color: AppColors.mainDarkBlueColor),
            onPressed: () => _openForm(context, existing: b),
          ),
          IconButton(
            icon: Icon(Icons.delete, color: AppColors.redColor),
            onPressed: () => _confirmDelete(context, b.id),
          ),
        ],
      ),
    );
  }

  Widget _placementSlot(
    BuildContext context,
    String placement,
    String label,
    List<BannerModel> matches,
  ) {
    final configured = matches.isNotEmpty ? matches.first : null;
    final location =
        _BannerFormDialogState._placementLocations[placement] ??
        (placement.startsWith('collection')
            ? 'Supporting image inside a Shop by Collection tab.'
            : 'Managed storefront placement.');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.offWhiteColor.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: configured == null
                ? Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_BannerFormDialogState
                              ._defaultStorefrontMedia[placement] !=
                          null)
                        Image.asset(
                          _BannerFormDialogState
                              ._defaultStorefrontMedia[placement]!,
                          width: 76,
                          height: 76,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 76,
                            height: 76,
                            color: AppColors.offWhiteColor,
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.greyBlueColor,
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 76,
                          height: 76,
                          color: AppColors.offWhiteColor,
                          child: Icon(
                            Icons.web_asset_outlined,
                            color: AppColors.greyBlueColor,
                          ),
                        ),
                      if (_BannerFormDialogState._defaultVideoPlacements
                          .contains(placement))
                        const Icon(
                          Icons.play_circle_fill,
                          color: Colors.white,
                          size: 28,
                        ),
                    ],
                  )
                : configured.mediaType == 'video'
                ? Container(
                    width: 76,
                    height: 76,
                    color: AppColors.mainDarkBlueColor,
                    child: const Icon(
                      Icons.play_circle_fill,
                      color: Colors.white,
                    ),
                  )
                : CachedNetworkImage(
                    imageUrl: configured.imageUrl,
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      width: 76,
                      height: 76,
                      color: AppColors.offWhiteColor,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.cairo14DarkBlueBold,
                ),
                const SizedBox(height: 3),
                Text(
                  location,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.cairo14greyBlueRegular,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: configured == null
                        ? AppColors.greyBlueColor.withValues(alpha: 0.1)
                        : AppColors.mainDarkBlueColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    configured == null ? 'Using website default' : 'Customized',
                    style: TextStyle(
                      color: configured == null
                          ? AppColors.greyBlueColor
                          : AppColors.mainDarkBlueColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (matches.length > 1)
                  Text(
                    '${matches.length} records use this slot; the first active record wins.',
                    style: TextStyle(color: AppColors.redColor, fontSize: 10),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: () => _openForm(
              context,
              existing: configured,
              initialPlacement: placement,
            ),
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    final cubit = context.read<BannersCubit>();
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Delete media?'),
        content: const Text(
          'This removes it from the selected app or storefront placement.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              cubit.deleteBanner(id);
            },
            child: Text('Delete', style: TextStyle(color: AppColors.redColor)),
          ),
        ],
      ),
    );
  }

  void _openForm(
    BuildContext context, {
    BannerModel? existing,
    String? initialPlacement,
  }) {
    final cubit = context.read<BannersCubit>();
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _BannerFormDialog(
          existing: existing,
          initialSurface: initialPlacement == null ? null : 'storefront',
          initialPlacement: initialPlacement,
        ),
      ),
    );
  }
}

/// Create/edit dialog for mobile banners and storefront media placements.
class _BannerFormDialog extends StatefulWidget {
  const _BannerFormDialog({
    this.existing,
    this.initialSurface,
    this.initialPlacement,
  });
  final BannerModel? existing;
  final String? initialSurface;
  final String? initialPlacement;

  @override
  State<_BannerFormDialog> createState() => _BannerFormDialogState();
}

class _BannerFormDialogState extends State<_BannerFormDialog> {
  late final TextEditingController _orderCtrl;
  late final TextEditingController _entityIdCtrl;
  late final TextEditingController _mediaUrlCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subtitleCtrl;
  late final TextEditingController _buttonLabelCtrl;
  late final TextEditingController _linkUrlCtrl;
  String? _entityType; // null | 'brand' | 'product' | 'category'
  String _surface = 'mobile';
  String _mediaType = 'image';
  String _placement = 'mobileHome';
  bool _isActive = true;
  String? _imageUrl;
  bool _uploading = false;

  // Target picker: fetched options for the current entity type, plus the
  // currently-selected option (drives the label shown in the search field).
  List<BannerTargetOption> _options = [];
  bool _loadingOptions = false;
  BannerTargetOption? _selectedOption;
  // Fallback: let the admin paste a raw id when the entity isn't in the list.
  bool _manualId = false;

  static const Map<String, String> _storefrontPlacements = {
    'hero': 'Main homepage hero',
    'saleBanner': 'Sale strip below hero',
    'storyPrimary': 'Main story photo and text',
    'storySecondary': 'Upper story photo',
    'storyTertiary': 'Lower story photo',
    'newArrivalPrimary': 'Latest Drops card 1',
    'newArrivalSecondary': 'Latest Drops card 2',
    'newArrivalTertiary': 'Latest Drops card 3',
    'shopTheLook': 'Shop This Look feature',
    'collectionWomen': 'Women main photo and tab text',
    'collectionWomenTwo': 'Women supporting photo 2',
    'collectionWomenThree': 'Women supporting photo 3',
    'collectionMen': 'Men main photo and tab text',
    'collectionMenTwo': 'Men supporting photo 2',
    'collectionMenThree': 'Men supporting photo 3',
    'collectionKids': 'Kids main photo and tab text',
    'collectionKidsTwo': 'Kids supporting photo 2',
    'collectionKidsThree': 'Kids supporting photo 3',
    'campaignPrimary': 'Main campaign feature',
    'campaignSecondary': 'Second campaign feature',
    'dressPrimary': 'Dress Edit main photo and text',
    'dressSecondary': 'Dress Edit supporting photo',
    'lookbookPrimary': 'Lookbook background',
    'lookbookSecondary': 'Lookbook product card',
    'testimonialOne': 'Customer review 1',
    'testimonialTwo': 'Customer review 2',
    'testimonialThree': 'Customer review 3',
    'journalOne': 'Labees Story card 1',
    'journalTwo': 'Labees Story card 2',
    'journalThree': 'Labees Story card 3',
    'journalFour': 'Labees Story card 4',
  };

  /// The exact checked-in media shown by labees.qa when an admin override does
  /// not exist. Video placements use their real poster frame for a useful
  /// still preview and display a play badge on top.
  static const Map<String, String> _defaultStorefrontMedia = {
    'hero': 'assets/images/storefront_defaults/hero-poster.jpg',
    'storyPrimary': 'assets/images/storefront_defaults/rich-1.webp',
    'storySecondary': 'assets/images/storefront_defaults/rich-2.webp',
    'storyTertiary': 'assets/images/storefront_defaults/rich-3.webp',
    'newArrivalPrimary':
        'assets/images/storefront_defaults/new-arrival-poster.jpg',
    'newArrivalSecondary': 'assets/images/storefront_defaults/new-bomber.jpg',
    'newArrivalTertiary': 'assets/images/storefront_defaults/new-jean.webp',
    'shopTheLook': 'assets/images/storefront_defaults/shop-look-poster.jpg',
    'collectionWomen': 'assets/images/storefront_defaults/collection-1.webp',
    'collectionWomenTwo': 'assets/images/storefront_defaults/collection-2.webp',
    'collectionWomenThree':
        'assets/images/storefront_defaults/collection-3.webp',
    'collectionMen': 'assets/images/storefront_defaults/collection-4.webp',
    'collectionMenTwo': 'assets/images/storefront_defaults/collection-5.webp',
    'collectionMenThree': 'assets/images/storefront_defaults/collection-6.webp',
    'collectionKids': 'assets/images/storefront_defaults/collection-7.webp',
    'collectionKidsTwo': 'assets/images/storefront_defaults/collection-8.webp',
    'collectionKidsThree':
        'assets/images/storefront_defaults/collection-9.webp',
    'campaignPrimary': 'assets/images/storefront_defaults/lookbook.webp',
    'campaignSecondary': 'assets/images/storefront_defaults/dress-1.jpg',
    'dressPrimary': 'assets/images/storefront_defaults/dress-1.jpg',
    'dressSecondary': 'assets/images/storefront_defaults/dress-2.jpg',
    'lookbookPrimary': 'assets/images/storefront_defaults/lookbook.webp',
    'lookbookSecondary': 'assets/images/storefront_defaults/lookbook-p1.webp',
    'testimonialOne': 'assets/images/storefront_defaults/testimonial-1.webp',
    'testimonialTwo': 'assets/images/storefront_defaults/testimonial-2.webp',
    'testimonialThree': 'assets/images/storefront_defaults/testimonial-3.webp',
    'journalOne': 'assets/images/storefront_defaults/blog-1.webp',
    'journalTwo': 'assets/images/storefront_defaults/blog-2.webp',
    'journalThree': 'assets/images/storefront_defaults/blog-3.webp',
    'journalFour': 'assets/images/storefront_defaults/blog-4.webp',
  };

  static const Set<String> _defaultVideoPlacements = {
    'hero',
    'newArrivalPrimary',
    'shopTheLook',
  };

  static const Map<String, String> _placementLocations = {
    'hero': 'Full-width video/image at the very top of the homepage.',
    'saleBanner': 'Optional sale strip directly below the homepage hero.',
    'storyPrimary':
        'Large editorial story block shown in screenshot 1. This entry also controls its heading, small label and button.',
    'storySecondary':
        'Small floating image at the upper-right of the editorial story block.',
    'storyTertiary':
        'Small floating image at the lower-right of the editorial story block.',
    'newArrivalPrimary': 'First large Latest Drops card shown in screenshot 2.',
    'newArrivalSecondary':
        'Second large Latest Drops card shown in screenshot 2.',
    'newArrivalTertiary':
        'Third large Latest Drops card shown in screenshot 2.',
    'shopTheLook':
        'Large left-side image/video in the Shop this look block shown in screenshot 3.',
    'collectionWomen':
        'First Shop by Collection tab shown in screenshot 4. It also controls the section label and first tab text.',
    'collectionMen':
        'Second Shop by Collection tab; its title changes the second large tab label.',
    'collectionKids':
        'Third Shop by Collection tab; its title changes the third large tab label.',
    'campaignPrimary':
        'First wide promotional campaign tile below Shop by Collection.',
    'campaignSecondary': 'Second optional promotional/sale campaign tile.',
    'dressPrimary': 'Main image and copy for The Dress Edit section.',
    'dressSecondary': 'Secondary image beside The Dress Edit main image.',
    'lookbookPrimary': 'Large interactive lookbook background image.',
    'lookbookSecondary': 'Lookbook product card image and its name/price copy.',
    'testimonialOne':
        'First customer review card: photo, quote and customer name.',
    'testimonialTwo':
        'Second customer review card: photo, quote and customer name.',
    'testimonialThree':
        'Third customer review card: photo, quote and customer name.',
    'journalOne':
        'First Labees Stories article card: image, category and headline.',
    'journalTwo':
        'Second Labees Stories article card: image, category and headline.',
    'journalThree':
        'Third Labees Stories article card: image, category and headline.',
    'journalFour':
        'Fourth Labees Stories article card: image, category and headline.',
  };

  static const Map<String, String> _placementRatios = {
    'hero': '16:9 landscape; MP4/WebM or image',
    'storyPrimary': '3:4 portrait image',
    'storySecondary': '1:1 square image',
    'storyTertiary': '4:5 portrait image',
    'newArrivalPrimary': '3:4 portrait; video or image',
    'newArrivalSecondary': '3:4 portrait image',
    'newArrivalTertiary': '3:4 portrait image',
    'shopTheLook': '4:5 portrait; video or image',
    'collectionWomen': '3:4 portrait image',
    'collectionWomenTwo': '1:1 square image',
    'collectionWomenThree': '4:5 portrait image',
    'collectionMen': '3:4 portrait image',
    'collectionMenTwo': '1:1 square image',
    'collectionMenThree': '4:5 portrait image',
    'collectionKids': '3:4 portrait image',
    'collectionKidsTwo': '1:1 square image',
    'collectionKidsThree': '4:5 portrait image',
    'campaignPrimary': '16:9 landscape image',
    'campaignSecondary': '16:9 landscape image',
    'dressPrimary': '4:5 portrait image',
    'dressSecondary': '4:5 portrait image',
    'lookbookPrimary': '16:9 landscape image',
    'lookbookSecondary': '3:4 product image',
    'testimonialOne': '1:1 square image',
    'testimonialTwo': '1:1 square image',
    'testimonialThree': '1:1 square image',
    'journalOne': '4:3 landscape image',
    'journalTwo': '4:3 landscape image',
    'journalThree': '4:3 landscape image',
    'journalFour': '4:3 landscape image',
  };

  static const Set<String> _titlePlacements = {
    'hero',
    'saleBanner',
    'storyPrimary',
    'newArrivalPrimary',
    'newArrivalSecondary',
    'newArrivalTertiary',
    'shopTheLook',
    'collectionWomen',
    'collectionMen',
    'collectionKids',
    'campaignPrimary',
    'campaignSecondary',
    'dressPrimary',
    'lookbookSecondary',
    'testimonialOne',
    'testimonialTwo',
    'testimonialThree',
    'journalOne',
    'journalTwo',
    'journalThree',
    'journalFour',
  };

  static const Set<String> _subtitlePlacements = {
    'hero',
    'saleBanner',
    'storyPrimary',
    'newArrivalPrimary',
    'newArrivalSecondary',
    'newArrivalTertiary',
    'shopTheLook',
    'collectionWomen',
    'campaignPrimary',
    'campaignSecondary',
    'dressPrimary',
    'lookbookSecondary',
    'testimonialOne',
    'testimonialTwo',
    'testimonialThree',
    'journalOne',
    'journalTwo',
    'journalThree',
    'journalFour',
  };

  static const Set<String> _buttonPlacements = {
    'hero',
    'saleBanner',
    'storyPrimary',
    'newArrivalPrimary',
    'newArrivalSecondary',
    'newArrivalTertiary',
    'campaignPrimary',
    'campaignSecondary',
    'dressPrimary',
  };

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _orderCtrl = TextEditingController(text: '${e?.order ?? 0}');
    _entityIdCtrl = TextEditingController(text: e?.entityId ?? '');
    _mediaUrlCtrl = TextEditingController(text: e?.imageUrl ?? '');
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _subtitleCtrl = TextEditingController(text: e?.subtitle ?? '');
    _buttonLabelCtrl = TextEditingController(text: e?.buttonLabel ?? '');
    _linkUrlCtrl = TextEditingController(text: e?.linkUrl ?? '');
    _entityType = (e?.entityType?.isEmpty ?? true) ? null : e!.entityType;
    _surface = e?.surface ?? widget.initialSurface ?? 'mobile';
    _placement =
        e?.placement ??
        widget.initialPlacement ??
        (_surface == 'storefront' ? 'hero' : 'mobileHome');
    _mediaType =
        e?.mediaType ??
        (_defaultVideoPlacements.contains(_placement) ? 'video' : 'image');
    _isActive = e?.isActive ?? true;
    _imageUrl = e?.imageUrl;
    for (final controller in [_titleCtrl, _subtitleCtrl, _buttonLabelCtrl]) {
      controller.addListener(_refreshPreview);
    }
    // Edit mode with an existing target id: default to manual entry so the id
    // is visible; the admin can switch to search to replace it.
    _manualId = (e?.entityId?.isNotEmpty ?? false);
    if (_entityType != null) _loadOptions();
  }

  @override
  void dispose() {
    for (final controller in [_titleCtrl, _subtitleCtrl, _buttonLabelCtrl]) {
      controller.removeListener(_refreshPreview);
    }
    _orderCtrl.dispose();
    _entityIdCtrl.dispose();
    _mediaUrlCtrl.dispose();
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _buttonLabelCtrl.dispose();
    _linkUrlCtrl.dispose();
    super.dispose();
  }

  void _refreshPreview() {
    if (mounted) setState(() {});
  }

  String get _locationDescription {
    if (_placementLocations.containsKey(_placement)) {
      return _placementLocations[_placement]!;
    }
    if (_placement.startsWith('collection')) {
      return 'Supporting image inside the selected Shop by Collection tab.';
    }
    return 'Managed storefront media placement.';
  }

  String get _recommendedFormat =>
      _placementRatios[_placement] ?? 'High-resolution image';

  bool get _supportsTitle => _titlePlacements.contains(_placement);
  bool get _supportsSubtitle => _subtitlePlacements.contains(_placement);
  bool get _supportsButton => _buttonPlacements.contains(_placement);

  Widget _previewMedia({BoxFit fit = BoxFit.cover}) {
    final url = _mediaUrlCtrl.text.trim();
    final defaultUrl = _defaultStorefrontMedia[_placement];
    if (url.isEmpty && defaultUrl != null) {
      final image = Image.asset(
        defaultUrl,
        fit: fit,
        errorBuilder: (_, _, _) => Container(
          color: const Color(0xFFE8EBEF),
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image_outlined,
            color: Color(0xFF697483),
          ),
        ),
      );
      if (_defaultVideoPlacements.contains(_placement)) {
        return Stack(
          fit: StackFit.expand,
          children: [
            image,
            const Center(
              child: Icon(
                Icons.play_circle_fill,
                color: Colors.white,
                size: 52,
              ),
            ),
          ],
        );
      }
      return image;
    }
    if (_mediaType == 'video') {
      return Container(
        color: const Color(0xFFCDD3DA),
        alignment: Alignment.center,
        child: const Icon(
          Icons.play_circle_fill,
          color: Colors.white,
          size: 52,
        ),
      );
    }
    if (url.isEmpty) {
      return Container(
        color: const Color(0xFFE8EBEF),
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_outlined,
          color: Color(0xFF697483),
          size: 42,
        ),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      errorWidget: (_, _, _) => Container(
        color: const Color(0xFFE8EBEF),
        alignment: Alignment.center,
        child: const Icon(
          Icons.broken_image_outlined,
          color: Color(0xFF697483),
        ),
      ),
    );
  }

  Widget _previewCopy({
    Color color = const Color(0xFF263141),
    bool centered = false,
  }) {
    final title = _titleCtrl.text.trim().isEmpty
        ? 'Your main headline'
        : _titleCtrl.text.trim();
    final subtitle = _subtitleCtrl.text.trim().isEmpty
        ? 'Supporting text or section label'
        : _subtitleCtrl.text.trim();
    final button = _buttonLabelCtrl.text.trim().isEmpty
        ? 'SHOP NOW'
        : _buttonLabelCtrl.text.trim();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (_supportsSubtitle) ...[
          Text(
            subtitle,
            textAlign: centered ? TextAlign.center : TextAlign.start,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color.withValues(alpha: 0.82),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 5),
        ],
        if (_supportsTitle)
          Text(
            title,
            textAlign: centered ? TextAlign.center : TextAlign.start,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        if (_supportsButton) ...[
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            color: color,
            child: Text(
              button,
              style: const TextStyle(color: Colors.white, fontSize: 9),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPlacementPreview() {
    Widget content;
    if (!_supportsTitle && !_supportsSubtitle && !_supportsButton) {
      content = _previewMedia();
    } else if (_placement == 'storyPrimary') {
      content = Stack(
        children: [
          Positioned(
            left: 18,
            top: 26,
            bottom: 26,
            width: 105,
            child: _previewMedia(),
          ),
          Positioned(
            right: 16,
            top: 18,
            width: 68,
            height: 68,
            child: _previewMedia(),
          ),
          Center(
            child: SizedBox(width: 250, child: _previewCopy(centered: true)),
          ),
        ],
      );
    } else if ({
      'collectionWomen',
      'collectionMen',
      'collectionKids',
    }.contains(_placement)) {
      content = Container(
        color: const Color(0xFF1F1F1F),
        child: Stack(
          children: [
            Positioned(
              left: 18,
              top: 30,
              bottom: 30,
              width: 100,
              child: _previewMedia(),
            ),
            Positioned(
              right: 18,
              top: 44,
              bottom: 44,
              width: 118,
              child: _previewMedia(),
            ),
            Center(
              child: SizedBox(
                width: 235,
                child: _previewCopy(color: Colors.white, centered: true),
              ),
            ),
          ],
        ),
      );
    } else if (_placement == 'shopTheLook') {
      content = Row(
        children: [
          Expanded(child: _previewMedia()),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: _previewCopy(),
            ),
          ),
        ],
      );
    } else {
      content = Stack(
        fit: StackFit.expand,
        children: [
          _previewMedia(),
          Container(color: Colors.black.withValues(alpha: 0.18)),
          Positioned(
            left: 20,
            right: 20,
            bottom: 18,
            child: _previewCopy(color: Colors.white),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Storefront preview', style: TextStyles.cairo16BlackMedium),
        Gap(6.h),
        Container(
          height: 230,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.offWhiteColor,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: AppColors.greyBlueColor.withValues(alpha: 0.25),
            ),
          ),
          child: content,
        ),
        Gap(8.h),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.mainDarkBlueColor.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Where it appears', style: TextStyles.cairo14DarkBlueBold),
              Text(
                _locationDescription,
                style: TextStyles.cairo14greyBlueRegular,
              ),
              Gap(4.h),
              Text(
                'Recommended: $_recommendedFormat',
                style: TextStyles.cairo14greyBlueRegular,
              ),
              Text(
                'Preview is representative; the live site keeps its responsive desktop/mobile layout.',
                style: TextStyles.cairo14greyBlueRegular,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Loads the selectable options for the current [_entityType] from the
  /// backend (brands / products / categories). Called on type change.
  Future<void> _loadOptions({String? search}) async {
    final type = _entityType;
    if (type == null) return;
    setState(() => _loadingOptions = true);
    final options = await context.read<BannersCubit>().fetchTargetOptions(
      type,
      search: search,
    );
    if (!mounted) return;
    setState(() {
      _options = options;
      _loadingOptions = false;
    });
  }

  void _onEntityTypeChanged(String? type) {
    setState(() {
      _entityType = type;
      _selectedOption = null;
      _options = [];
      _manualId = false;
      _entityIdCtrl.clear();
    });
    if (type != null) _loadOptions();
  }

  Future<void> _pickMedia() async {
    final cubit = context.read<BannersCubit>();
    final picker = ImagePicker();
    final XFile? file = _mediaType == 'video'
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final size = await file.length();
    if (size > 25 * 1024 * 1024) {
      if (mounted) {
        AppNotifications.showError(
          context,
          'Media must be 25 MB or smaller. Compress the video and try again.',
        );
      }
      return;
    }
    setState(() => _uploading = true);
    final url = await cubit.uploadImage(file);
    if (!mounted) return;
    setState(() {
      _uploading = false;
      if (url != null) {
        _imageUrl = url;
        _mediaUrlCtrl.text = url;
      }
    });
  }

  void _onSurfaceChanged(String? value) {
    if (value == null) return;
    setState(() {
      _surface = value;
      if (value == 'mobile') {
        _placement = 'mobileHome';
        _mediaType = 'image';
      } else if (_placement == 'mobileHome') {
        _placement = 'hero';
      }
    });
  }

  /// Resolves the chosen target id: the picked option's id, or the manually
  /// typed id when the fallback is on.
  String get _resolvedEntityId =>
      _manualId ? _entityIdCtrl.text.trim() : (_selectedOption?.id ?? '');

  /// The searchable dropdown (Autocomplete) + a manual-ID fallback toggle. The
  /// label of each option is what the admin sees; the id is what gets saved.
  Widget _buildTargetPicker() {
    final typeLabel = switch (_entityType) {
      'brand' => 'brand / store',
      'product' => 'product',
      'category' => 'collection',
      _ => 'target',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_manualId)
          TextField(
            controller: _entityIdCtrl,
            decoration: InputDecoration(
              labelText: 'Paste $typeLabel ID',
              hintText: 'Enter the id manually',
            ),
          )
        else
          Autocomplete<BannerTargetOption>(
            displayStringForOption: (o) => o.name,
            optionsBuilder: (value) {
              final q = value.text.trim().toLowerCase();
              // Products/brands support server search; refresh on typing.
              if (q.isNotEmpty &&
                  (_entityType == 'brand' || _entityType == 'product')) {
                _loadOptions(search: q);
              }
              if (q.isEmpty) return _options;
              return _options.where((o) => o.name.toLowerCase().contains(q));
            },
            onSelected: (o) => setState(() {
              _selectedOption = o;
              _entityIdCtrl.text = o.id;
            }),
            fieldViewBuilder:
                (context, textController, focusNode, onFieldSubmitted) {
                  return TextField(
                    controller: textController,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      labelText: 'Search $typeLabel',
                      hintText: 'Type to search…',
                      suffixIcon: _loadingOptions
                          ? Padding(
                              padding: EdgeInsets.all(12.w),
                              child: const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : const Icon(Icons.search),
                    ),
                  );
                },
          ),
        Gap(4.h),
        if (_selectedOption != null && !_manualId)
          Text(
            'Selected: ${_selectedOption!.name}',
            style: TextStyles.cairo14greyBlueRegular,
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => setState(() {
              _manualId = !_manualId;
              _selectedOption = null;
              _entityIdCtrl.clear();
            }),
            child: Text(
              _manualId ? 'Search instead' : "Can't find it? Enter ID manually",
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedOptions() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.offWhiteColor.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.2),
        ),
      ),
      child: ExpansionTile(
        leading: Icon(Icons.tune, color: AppColors.mainDarkBlueColor),
        title: Text('Advanced options', style: TextStyles.cairo16BlackMedium),
        subtitle: Text(
          'Links, display order and technical settings',
          style: TextStyles.cairo14greyBlueRegular,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          TextField(
            controller: _mediaUrlCtrl,
            onChanged: (value) => setState(() => _imageUrl = value.trim()),
            decoration: const InputDecoration(
              labelText: 'Media URL',
              hintText: 'https://… (normally filled after upload)',
            ),
          ),
          if (_surface == 'storefront') ...[
            Gap(12.h),
            TextField(
              controller: _linkUrlCtrl,
              decoration: const InputDecoration(
                labelText: 'External link URL (optional)',
                hintText: 'https://…',
              ),
            ),
          ],
          Gap(12.h),
          TextField(
            controller: _orderCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Display order'),
          ),
          Gap(12.h),
          DropdownButtonFormField<String?>(
            initialValue: _entityType,
            decoration: const InputDecoration(
              labelText: 'Open when clicked (optional)',
            ),
            items: const [
              DropdownMenuItem(value: null, child: Text('Nothing')),
              DropdownMenuItem(value: 'brand', child: Text('Brand / Store')),
              DropdownMenuItem(value: 'product', child: Text('Product')),
              DropdownMenuItem(
                value: 'category',
                child: Text('Collection / Category'),
              ),
            ],
            onChanged: _onEntityTypeChanged,
          ),
          if (_entityType != null) ...[Gap(12.h), _buildTargetPicker()],
          Gap(8.h),
          SwitchListTile(
            value: _isActive,
            activeThumbColor: AppColors.mainDarkBlueColor,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Show this content',
              style: TextStyles.cairo16BlackMedium,
            ),
            subtitle: Text(
              'Turn this off to temporarily use the website default.',
              style: TextStyles.cairo14greyBlueRegular,
            ),
            onChanged: (v) => setState(() => _isActive = v),
          ),
        ],
      ),
    );
  }

  void _save() {
    _imageUrl = _mediaUrlCtrl.text.trim();
    if (_imageUrl == null || _imageUrl!.isEmpty) {
      AppNotifications.showError(
        context,
        'Upload media or enter its HTTPS URL',
      );
      return;
    }
    final mediaUri = Uri.tryParse(_imageUrl!);
    if (mediaUri == null || mediaUri.scheme != 'https') {
      AppNotifications.showError(context, 'Media URL must start with https://');
      return;
    }
    final link = _optional(_linkUrlCtrl.text);
    if (link != null && Uri.tryParse(link)?.scheme != 'https') {
      AppNotifications.showError(context, 'Link URL must start with https://');
      return;
    }
    final targetId = _resolvedEntityId;
    final hasTarget = _entityType != null && targetId.isNotEmpty;
    final body = BannerRequestModel(
      imageUrl: _imageUrl!,
      surface: _surface,
      mediaType: _mediaType,
      placement: _placement,
      title: _optional(_titleCtrl.text),
      subtitle: _optional(_subtitleCtrl.text),
      buttonLabel: _optional(_buttonLabelCtrl.text),
      linkUrl: _optional(_linkUrlCtrl.text),
      entityType: hasTarget ? _entityType : null,
      entityId: hasTarget ? targetId : null,
      isActive: _isActive,
      order: int.tryParse(_orderCtrl.text.trim()) ?? 0,
    );
    final cubit = context.read<BannersCubit>();
    if (widget.existing == null) {
      cubit.createBanner(body);
    } else {
      cubit.updateBanner(widget.existing!.id, body);
    }
    Navigator.pop(context);
  }

  String? _optional(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Media' : 'Edit Media'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _surface,
                decoration: const InputDecoration(labelText: 'Show on'),
                items: const [
                  DropdownMenuItem(
                    value: 'mobile',
                    child: Text('Mobile app home'),
                  ),
                  DropdownMenuItem(
                    value: 'storefront',
                    child: Text('Web storefront'),
                  ),
                ],
                onChanged: _onSurfaceChanged,
              ),
              Gap(12.h),
              if (_surface == 'storefront') ...[
                DropdownButtonFormField<String>(
                  initialValue: _placement,
                  decoration: const InputDecoration(
                    labelText: 'Storefront placement',
                  ),
                  items: _storefrontPlacements.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _placement = value;
                        if (_mediaUrlCtrl.text.trim().isEmpty) {
                          _mediaType = _defaultVideoPlacements.contains(value)
                              ? 'video'
                              : 'image';
                        }
                      });
                    }
                  },
                ),
                Gap(12.h),
                DropdownButtonFormField<String>(
                  initialValue: _mediaType,
                  decoration: const InputDecoration(labelText: 'Media type'),
                  items: const [
                    DropdownMenuItem(value: 'image', child: Text('Image')),
                    DropdownMenuItem(
                      value: 'video',
                      child: Text('Video (MP4/WebM)'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _mediaType = value);
                  },
                ),
                Gap(12.h),
              ],
              if (_surface == 'storefront') ...[
                _buildPlacementPreview(),
                Gap(16.h),
              ],
              // Media preview + picker
              GestureDetector(
                onTap: _uploading ? null : _pickMedia,
                child: Container(
                  height: 120.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.offWhiteColor,
                    borderRadius: BorderRadius.circular(10.r),
                    image:
                        (_mediaType == 'image' &&
                            _imageUrl != null &&
                            _imageUrl!.isNotEmpty)
                        ? DecorationImage(
                            image: CachedNetworkImageProvider(_imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _uploading
                      ? Center(
                          child: CircularProgressIndicator(
                            color: AppColors.mainDarkBlueColor,
                          ),
                        )
                      : (_imageUrl == null || _imageUrl!.isEmpty)
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.upload,
                                color: AppColors.mainDarkBlueColor,
                              ),
                              Gap(6.h),
                              Text(
                                'Tap to upload $_mediaType (max 25 MB)',
                                style: TextStyles.cairo14greyBlueRegular,
                              ),
                            ],
                          ),
                        )
                      : _mediaType == 'video'
                      ? const Center(
                          child: Icon(
                            Icons.play_circle_fill,
                            color: Colors.white,
                            size: 48,
                          ),
                        )
                      : null,
                ),
              ),
              if (_surface == 'storefront') ...[
                if (_supportsTitle) ...[
                  Gap(12.h),
                  TextField(
                    controller: _titleCtrl,
                    maxLength: 160,
                    decoration: const InputDecoration(
                      labelText: 'Main headline / item title (optional)',
                    ),
                  ),
                ],
                if (_supportsSubtitle) ...[
                  Gap(8.h),
                  TextField(
                    controller: _subtitleCtrl,
                    maxLength: 500,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Supporting text / small label (optional)',
                    ),
                  ),
                ],
                if (_supportsButton) ...[
                  Gap(8.h),
                  TextField(
                    controller: _buttonLabelCtrl,
                    maxLength: 80,
                    decoration: const InputDecoration(
                      labelText: 'Button / call-to-action text (optional)',
                    ),
                  ),
                ],
              ],
              Gap(16.h),
              _buildAdvancedOptions(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        AppTextButton(
          text: 'Save',
          onPressed: _save,
          textStyle: TextStyles.cairo14WhiteBold,
        ),
      ],
    );
  }
}

class _StorefrontSection {
  const _StorefrontSection({
    required this.title,
    required this.description,
    required this.icon,
    required this.placements,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<String> placements;
}
