import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:labees_dashboard/core/helpers/image_url_helper.dart';
import 'package:labees_dashboard/core/localization/locale_keys.g.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/banners/presentation/screens/banners_management_screen.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_model.dart';
import 'package:labees_dashboard/features/home_sections/data/models/home_section_request_model.dart';
import 'package:labees_dashboard/features/home_sections/presentation/cubits/home_sections_cubit.dart';
import 'package:labees_dashboard/features/home_sections/presentation/cubits/home_sections_state.dart';

class HomeSectionsManagementScreen extends StatelessWidget {
  const HomeSectionsManagementScreen({super.key});

  static const routePath = '/admin/home-sections';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.instance<HomeSectionsCubit>()..loadEntries(),
      child: const _HomeSectionsView(),
    );
  }
}

class _HomeSectionsView extends StatelessWidget {
  const _HomeSectionsView();

  static const sections = [
    'curatedCampaign',
    'popularBrands',
    'hotPicks',
    'latestDrops',
    'availableNow',
    'shopTheLook',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<HomeSectionsCubit, HomeSectionsState>(
        listenWhen: (_, state) =>
            state is HomeSectionsSaved || state is HomeSectionsSaveError,
        listener: (context, state) {
          if (state is HomeSectionsSaved) {
            AppNotifications.showSuccess(
              context,
              context.tr(LocaleKeys.home_sections_saved),
            );
          } else if (state is HomeSectionsSaveError) {
            AppNotifications.showError(context, state.message);
          }
        },
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 22.h, 24.w, 14.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Homepage Products & Brands',
                      style: TextStyles.cairo22DarkBlueBold,
                    ),
                    Gap(4.h),
                    Text(
                      'Choose exactly which products and brands appear in each website homepage row.',
                      style: TextStyles.cairo14greyBlueRegular,
                    ),
                  ],
                ),
              ),
              Expanded(child: _content(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, HomeSectionsState state) {
    if (state is HomeSectionsError) {
      return ErrorRetryWidget(
        onRetry: context.read<HomeSectionsCubit>().loadEntries,
      );
    }
    if (state is HomeSectionsSuccess) {
      return ListView.separated(
        padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 28.h),
        itemCount: sections.length,
        separatorBuilder: (_, _) => Gap(18.h),
        itemBuilder: (context, index) {
          final section = sections[index];
          final entries =
              state.entries.where((entry) => entry.section == section).toList()
                ..sort((a, b) => a.order.compareTo(b.order));
          return _SectionPanel(section: section, entries: entries);
        },
      );
    }
    return Center(
      child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor),
    );
  }
}

class _SectionPanel extends StatelessWidget {
  const _SectionPanel({required this.section, required this.entries});

  final String section;
  final List<HomeSectionModel> entries;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _sectionLabel(context, section),
                  style: TextStyles.cairo18DarkBlueBold,
                ),
              ),
              TextButton.icon(
                onPressed: () => _openForm(context, section: section),
                icon: const Icon(Icons.add),
                label: Text(context.tr(LocaleKeys.home_sections_addEntry)),
              ),
            ],
          ),
          Text(
            _sectionDescription(section),
            style: TextStyles.cairo14greyBlueRegular,
          ),
          if (section == 'shopTheLook') ...[
            Gap(10.h),
            Container(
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
                      'These numbered slots are the products on the right. The image or video on the left is managed in Storefront & App Media.',
                      style: TextStyles.cairo14greyBlueRegular,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        context.go(BannersManagementScreen.routePath),
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: const Text('Manage video'),
                  ),
                ],
              ),
            ),
          ],
          Gap(8.h),
          if (entries.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 22.h),
              child: Text(
                context.tr(LocaleKeys.home_sections_emptySection),
                textAlign: TextAlign.center,
                style: TextStyles.cairo14greyBlueRegular,
              ),
            )
          else
            for (var index = 0; index < entries.length; index++) ...[
              _EntryCard(
                entry: entries[index],
                slotNumber: index + 1,
                canMoveUp: index > 0,
                canMoveDown: index < entries.length - 1,
                onMoveUp: () => _move(context, index, index - 1),
                onMoveDown: () => _move(context, index, index + 1),
              ),
              if (index < entries.length - 1) Gap(10.h),
            ],
        ],
      ),
    );
  }

  void _move(BuildContext context, int from, int to) {
    if (to < 0 || to >= entries.length) return;
    final reordered = [...entries];
    final moved = reordered.removeAt(from);
    reordered.insert(to, moved);
    context.read<HomeSectionsCubit>().reorderEntries(reordered);
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.slotNumber,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final HomeSectionModel entry;
  final int slotNumber;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  @override
  Widget build(BuildContext context) {
    final fallbackInitials = entry.title
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0])
        .take(2)
        .join()
        .toUpperCase();
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.offWhiteColor.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(9.r),
            child: entry.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: ImageHelper.getFullImageUrl(entry.imageUrl),
                    width: 72.w,
                    height: 72.h,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      width: 72.w,
                      height: 72.h,
                      color: AppColors.greyBlueColor,
                      alignment: Alignment.center,
                      child: Text(
                        fallbackInitials,
                        style: TextStyles.cairo16WhiteBold,
                      ),
                    ),
                  )
                : Container(
                    width: 72.w,
                    height: 72.h,
                    color: AppColors.greyBlueColor,
                    alignment: Alignment.center,
                    child: Text(
                      fallbackInitials,
                      style: TextStyles.cairo16WhiteBold,
                    ),
                  ),
          ),
          Gap(14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title.isEmpty ? entry.entityId : entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.cairo16BlackMedium,
                ),
                Gap(3.h),
                Text(
                  'Website slot $slotNumber · ${context.tr(LocaleKeys.home_sections_order)} ${entry.order}',
                  style: TextStyles.cairo14greyBlueRegular,
                ),
              ],
            ),
          ),
          Switch(
            value: entry.isActive,
            activeThumbColor: AppColors.mainDarkBlueColor,
            onChanged: (value) =>
                context.read<HomeSectionsCubit>().toggleEntry(entry.id, value),
          ),
          IconButton(
            tooltip: context.tr(LocaleKeys.home_sections_moveUp),
            onPressed: canMoveUp ? onMoveUp : null,
            icon: const Icon(Icons.keyboard_arrow_up),
          ),
          IconButton(
            tooltip: context.tr(LocaleKeys.home_sections_moveDown),
            onPressed: canMoveDown ? onMoveDown : null,
            icon: const Icon(Icons.keyboard_arrow_down),
          ),
          IconButton(
            tooltip: context.tr(LocaleKeys.common_update),
            onPressed: () =>
                _openForm(context, section: entry.section, existing: entry),
            icon: Icon(Icons.edit_outlined, color: AppColors.mainDarkBlueColor),
          ),
          IconButton(
            tooltip: context.tr(LocaleKeys.home_sections_delete),
            onPressed: () => _confirmDelete(context, entry),
            icon: Icon(Icons.delete_outline, color: AppColors.redColor),
          ),
        ],
      ),
    );
  }
}

void _confirmDelete(BuildContext context, HomeSectionModel entry) {
  final cubit = context.read<HomeSectionsCubit>();
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.tr(LocaleKeys.home_sections_deleteTitle)),
      content: Text(context.tr(LocaleKeys.home_sections_deleteBody)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(context.tr(LocaleKeys.common_cancel)),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            cubit.deleteEntry(entry.id);
          },
          child: Text(
            context.tr(LocaleKeys.home_sections_delete),
            style: TextStyle(color: AppColors.redColor),
          ),
        ),
      ],
    ),
  );
}

void _openForm(
  BuildContext context, {
  required String section,
  HomeSectionModel? existing,
}) {
  final cubit = context.read<HomeSectionsCubit>();
  showDialog<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _HomeSectionFormDialog(
        initialSection: section,
        existing: existing,
      ),
    ),
  );
}

class _HomeSectionFormDialog extends StatefulWidget {
  const _HomeSectionFormDialog({required this.initialSection, this.existing});

  final String initialSection;
  final HomeSectionModel? existing;

  @override
  State<_HomeSectionFormDialog> createState() => _HomeSectionFormDialogState();
}

class _HomeSectionFormDialogState extends State<_HomeSectionFormDialog> {
  late String _section;
  late bool _isActive;
  late final TextEditingController _orderController;
  HomeSectionTargetOption? _selected;
  List<HomeSectionTargetOption> _options = const [];
  bool _loadingOptions = false;
  String? _imageUrl;
  bool _uploadingImage = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _section = existing?.section ?? widget.initialSection;
    _isActive = existing?.isActive ?? true;
    _orderController = TextEditingController(text: '${existing?.order ?? 0}');
    if (existing != null) {
      _selected = HomeSectionTargetOption(
        id: existing.entityId,
        name: existing.title,
        imageUrl: existing.imageUrl,
      );
      _imageUrl = existing.imageUrl;
    }
    _loadOptions();
  }

  Future<void> _pickImage() async {
    final cubit = context.read<HomeSectionsCubit>();
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return;
    setState(() => _uploadingImage = true);
    final url = await cubit.uploadImage(image);
    if (!mounted) return;
    setState(() {
      _uploadingImage = false;
      if (url != null) _imageUrl = url;
    });
    if (url == null && mounted) {
      AppNotifications.showError(context, 'Image upload failed');
    }
  }

  @override
  void dispose() {
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    setState(() => _loadingOptions = true);
    final options = await context.read<HomeSectionsCubit>().fetchOptions(
      _section,
    );
    if (!mounted) return;
    setState(() {
      _options = options;
      _loadingOptions = false;
    });
  }

  void _changeSection(String? section) {
    if (section == null || section == _section) return;
    setState(() {
      _section = section;
      _selected = null;
      _imageUrl = null;
      _options = const [];
    });
    _loadOptions();
  }

  void _save() {
    final selected = _selected;
    if (selected == null || selected.id.isEmpty) {
      AppNotifications.showError(
        context,
        context.tr(LocaleKeys.home_sections_selectRequired),
      );
      return;
    }
    final request = HomeSectionRequestModel(
      section: _section,
      entityId: selected.id,
      // Brand cards always use the selected brand's own logo/cover. Custom
      // images are only meaningful for editorial/product placements.
      imageUrl: _section == 'popularBrands' ? null : _imageUrl,
      isActive: _isActive,
      order: int.tryParse(_orderController.text.trim()) ?? 0,
    );
    final cubit = context.read<HomeSectionsCubit>();
    if (widget.existing == null) {
      cubit.createEntry(request);
    } else {
      cubit.updateEntry(widget.existing!.id, request);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        context.tr(
          widget.existing == null
              ? LocaleKeys.home_sections_addTitle
              : LocaleKeys.home_sections_editTitle,
        ),
      ),
      content: SizedBox(
        width: 460.w,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _section,
                decoration: InputDecoration(
                  labelText: context.tr(LocaleKeys.home_sections_section),
                ),
                items:
                    const [
                          'curatedCampaign',
                          'popularBrands',
                          'hotPicks',
                          'latestDrops',
                          'availableNow',
                          'shopTheLook',
                        ]
                        .map(
                          (section) => DropdownMenuItem(
                            value: section,
                            child: Text(_sectionLabel(context, section)),
                          ),
                        )
                        .toList(),
                onChanged: _changeSection,
              ),
              Gap(14.h),
              Autocomplete<HomeSectionTargetOption>(
                key: ValueKey(_section),
                initialValue: TextEditingValue(text: _selected?.name ?? ''),
                displayStringForOption: (option) => option.name,
                optionsBuilder: (value) {
                  final query = value.text.trim().toLowerCase();
                  if (query.isEmpty) return _options;
                  return _options.where(
                    (option) => option.name.toLowerCase().contains(query),
                  );
                },
                onSelected: (option) => setState(() {
                  _selected = option;
                  _imageUrl = null;
                }),
                fieldViewBuilder:
                    (context, controller, focusNode, onFieldSubmitted) {
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        onChanged: (value) {
                          if (value != _selected?.name) {
                            setState(() => _selected = null);
                          }
                        },
                        decoration: InputDecoration(
                          labelText: context.tr(
                            LocaleKeys.home_sections_selectItem,
                          ),
                          suffixIcon: _loadingOptions
                              ? Padding(
                                  padding: EdgeInsets.all(12.w),
                                  child: const SizedBox.square(
                                    dimension: 18,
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
              if (_section != 'popularBrands') ...[
                Gap(14.h),
                Text(
                  _section == 'curatedCampaign'
                      ? 'Campaign image (recommended)'
                      : 'Custom display image (optional)',
                  style: TextStyles.cairo14greyBlueRegular,
                ),
                Gap(8.h),
                GestureDetector(
                  onTap: _uploadingImage ? null : _pickImage,
                  child: Container(
                    height: 140.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.offWhiteColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _uploadingImage
                        ? const Center(child: CircularProgressIndicator())
                        : (_imageUrl ?? _selected?.imageUrl)?.isNotEmpty == true
                        ? CachedNetworkImage(
                            imageUrl: ImageHelper.getFullImageUrl(
                              _imageUrl ?? _selected!.imageUrl,
                            ),
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => const Center(
                              child: Icon(Icons.upload_outlined),
                            ),
                          )
                        : const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.upload_outlined),
                                Text('Tap to upload an image'),
                              ],
                            ),
                          ),
                  ),
                ),
              ],
              Gap(14.h),
              TextField(
                controller: _orderController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: context.tr(LocaleKeys.home_sections_order),
                ),
              ),
              Gap(8.h),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isActive,
                activeThumbColor: AppColors.mainDarkBlueColor,
                title: Text(context.tr(LocaleKeys.home_sections_active)),
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr(LocaleKeys.common_cancel)),
        ),
        TextButton(
          onPressed: _save,
          child: Text(context.tr(LocaleKeys.home_sections_save)),
        ),
      ],
    );
  }
}

String _sectionLabel(BuildContext context, String section) {
  if (section == 'curatedCampaign') return 'Curated by Labees campaign';
  return context.tr(switch (section) {
    'popularBrands' => LocaleKeys.home_sections_popularBrands,
    'hotPicks' => LocaleKeys.home_sections_hotPicks,
    'latestDrops' => LocaleKeys.home_sections_latestDrops,
    'availableNow' => 'Available Now',
    'shopTheLook' => 'Shop This Look',
    _ => LocaleKeys.home_sections_title,
  });
}

String _sectionDescription(String section) => switch (section) {
  'curatedCampaign' =>
    'The featured campaign image below the homepage product rows.',
  'popularBrands' =>
    'The designer cards in Popular Brands. Slot 1 appears first from the left.',
  'hotPicks' =>
    'Products in the Hot Picks carousel. Reorder them with the arrow buttons.',
  'latestDrops' => 'Products in the Latest Drops / Curated by Labees row.',
  'availableNow' =>
    'Products in the Available Now row. Only active products should be selected.',
  'shopTheLook' =>
    'The two product cards shown to the right of the Shop This Look video.',
  _ => 'Homepage content selected and ordered by the admin.',
};
