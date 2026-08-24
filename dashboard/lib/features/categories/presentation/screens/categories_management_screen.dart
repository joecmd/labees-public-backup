import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/core/helpers/app_dialogs.dart';
import 'package:labees_dashboard/core/network/models/category_content_model.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/categories/data/models/category_request_model.dart';
import 'package:labees_dashboard/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:labees_dashboard/features/categories/presentation/cubits/categories_state.dart';
import 'package:labees_dashboard/features/categories/presentation/widgets/category_expansion_tile.dart';

class CategoriesManagementScreen extends StatelessWidget {
  static const String routePath = '/admin/categories';

  const CategoriesManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: GetIt.instance<CategoriesCubit>(),
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatefulWidget {
  const _CategoriesView();

  @override
  State<_CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<_CategoriesView> {
  @override
  void initState() {
    super.initState();
    context.read<CategoriesCubit>().categoriesPagingController.refresh();
  }

  void _showCategoryForm(
    BuildContext ctx, {
    String? categoryId,
    String? parentId,
    CategoryModel? existing,
  }) {
    // FR-037: pre-populate edit fields with the category's existing data. The
    // list is fetched non-localized, so `contentObject` carries both languages
    // and seeds every name/description field directly.
    final content = existing?.contentObject;
    final nameEnCtrl = TextEditingController(text: content?.en?.name ?? '');
    final nameArCtrl = TextEditingController(text: content?.ar?.name ?? '');
    final descEnCtrl = TextEditingController(
      text: content?.en?.description ?? '',
    );
    final descArCtrl = TextEditingController(
      text: content?.ar?.description ?? '',
    );
    final slugCtrl = TextEditingController(text: existing?.slug ?? '');
    final imageUrl = ValueNotifier<String?>(existing?.imageUrl);
    final uploadingImage = ValueNotifier<bool>(false);
    final formKey = GlobalKey<FormState>();

    // FR-035: route through the app-themed dialog and dismiss via the dialog's
    // own context so Cancel/Save never blanks the underlying screen.
    AppDialogs.showAppDialog<void>(
      ctx,
      builder: (dialogContext) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              categoryId != null
                  ? 'admin_categories.edit'.tr()
                  : parentId != null
                  ? 'admin_categories.add_sub'.tr()
                  : 'admin_categories.add_main'.tr(),
              style: TextStyles.cairo18DarkBlueSemiBold,
            ),
            Gap(16.h),
            AppTextFormField(
              hintText: 'Name (English)',
              controller: nameEnCtrl,
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            Gap(12.h),
            AppTextFormField(
              hintText: 'Name (Arabic)',
              controller: nameArCtrl,
              validator: (_) => null,
            ),
            Gap(12.h),
            AppTextFormField(
              hintText: 'Description (English)',
              controller: descEnCtrl,
              maxLines: 3,
              validator: (_) => null,
            ),
            Gap(12.h),
            AppTextFormField(
              hintText: 'Description (Arabic)',
              controller: descArCtrl,
              maxLines: 3,
              validator: (_) => null,
            ),
            Gap(12.h),
            AppTextFormField(
              hintText: 'Slug',
              controller: slugCtrl,
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            Gap(12.h),
            ValueListenableBuilder<bool>(
              valueListenable: uploadingImage,
              builder: (context, uploading, child) =>
                  ValueListenableBuilder<String?>(
                    valueListenable: imageUrl,
                    builder: (context, url, child) => InkWell(
                      onTap: uploading
                          ? null
                          : () async {
                              final cubit = ctx.read<CategoriesCubit>();
                              final file = await ImagePicker().pickImage(
                                source: ImageSource.gallery,
                              );
                              if (file == null) return;
                              uploadingImage.value = true;
                              final uploaded = await cubit.uploadImage(file);
                              uploadingImage.value = false;
                              if (uploaded != null) {
                                imageUrl.value = uploaded;
                              } else if (ctx.mounted) {
                                AppNotifications.showError(
                                  ctx,
                                  'Category image upload failed',
                                );
                              }
                            },
                      child: Container(
                        height: 130.h,
                        width: double.infinity,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: AppColors.offWhiteColor,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: uploading
                            ? const Center(child: CircularProgressIndicator())
                            : url?.isNotEmpty == true
                            ? Image.network(
                                url!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Center(
                                  child: Icon(
                                    Icons.image_not_supported_outlined,
                                  ),
                                ),
                              )
                            : const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.upload_outlined),
                                    Text('Upload category image'),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),
            ),
            Gap(20.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppTextButton(
                  text: 'common.cancel'.tr(),
                  onPressed: () => AppDialogs.dismiss(dialogContext),
                  backgroundColor: Colors.transparent,
                  borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
                  textStyle: TextStyles.cairo14DarkBlueMedium,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  buttonMinSize: const Size(0, 0),
                  borderRadius: 8,
                ),
                Gap(8.w),
                AppTextButton(
                  text: 'common.saveChanges'.tr(),
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    AppDialogs.dismiss(dialogContext);
                    final nameEn = nameEnCtrl.text.trim();
                    final nameAr = nameArCtrl.text.trim();
                    final descEn = descEnCtrl.text.trim();
                    final descAr = descArCtrl.text.trim();
                    final newContent = CategoryContent(
                      en: CategoryLocaleContent(
                        name: nameEn,
                        description: descEn.isEmpty ? null : descEn,
                      ),
                      ar: (nameAr.isEmpty && descAr.isEmpty)
                          ? null
                          : CategoryLocaleContent(
                              name: nameAr.isEmpty ? null : nameAr,
                              description: descAr.isEmpty ? null : descAr,
                            ),
                    );
                    if (categoryId != null) {
                      ctx.read<CategoriesCubit>().updateCategory(
                        categoryId,
                        UpdateCategoryRequestModel(
                          content: newContent,
                          slug: slugCtrl.text.trim(),
                          imageUrl: imageUrl.value,
                        ),
                      );
                    } else {
                      ctx.read<CategoriesCubit>().createCategory(
                        CreateCategoryRequestModel(
                          content: newContent,
                          slug: slugCtrl.text.trim(),
                          imageUrl: imageUrl.value,
                          parentId: parentId,
                        ),
                      );
                    }
                  },
                  textStyle: TextStyles.cairo14WhiteBold,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  buttonMinSize: const Size(0, 0),
                  borderRadius: 8,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext ctx, String id) {
    AppDialogs.showAppDialog<void>(
      ctx,
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'admin_categories.delete_confirm'.tr(),
            style: TextStyles.cairo15DarkBlueRegular,
            textAlign: TextAlign.center,
          ),
          Gap(20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppTextButton(
                text: 'common.cancel'.tr(),
                onPressed: () => AppDialogs.dismiss(dialogContext),
                backgroundColor: Colors.transparent,
                borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
                textStyle: TextStyles.cairo14DarkBlueMedium,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                buttonMinSize: const Size(0, 0),
                borderRadius: 8,
              ),
              Gap(8.w),
              AppTextButton(
                text: 'common.ok'.tr(),
                onPressed: () {
                  AppDialogs.dismiss(dialogContext);
                  ctx.read<CategoriesCubit>().deleteCategory(id);
                },
                backgroundColor: AppColors.redColor,
                textStyle: TextStyles.cairo14WhiteBold,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                buttonMinSize: const Size(0, 0),
                borderRadius: 8,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoriesCubit, CategoriesState>(
      listenWhen: (_, curr) => curr.maybeWhen(
        createSuccess: () => true,
        createError: (_) => true,
        updateSuccess: () => true,
        updateError: (_) => true,
        deleteSuccess: () => true,
        deleteError: (_) => true,
        orElse: () => false,
      ),
      listener: (ctx, state) {
        state.whenOrNull(
          createSuccess: () {
            AppNotifications.showSuccess(
              ctx,
              'admin_categories.create_success'.tr(),
            );
            ctx.read<CategoriesCubit>().categoriesPagingController.refresh();
          },
          createError: (msg) => AppNotifications.showError(ctx, msg),
          updateSuccess: () {
            AppNotifications.showSuccess(
              ctx,
              'admin_categories.update_success'.tr(),
            );
            ctx.read<CategoriesCubit>().categoriesPagingController.refresh();
          },
          updateError: (msg) => AppNotifications.showError(ctx, msg),
          deleteSuccess: () {
            AppNotifications.showSuccess(
              ctx,
              'admin_categories.delete_success'.tr(),
            );
            ctx.read<CategoriesCubit>().categoriesPagingController.refresh();
          },
          deleteError: (msg) => AppNotifications.showError(ctx, msg),
        );
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context)),
            PagedSliverList<int, CategoryModel>(
              pagingController: context
                  .read<CategoriesCubit>()
                  .categoriesPagingController,
              builderDelegate: PagedChildBuilderDelegate<CategoryModel>(
                itemBuilder: (ctx, item, _) {
                  if (item.level > 0) return const SizedBox.shrink();
                  final cubit = ctx.read<CategoriesCubit>();
                  final subs = cubit.subCategoriesByParentId[item.id] ?? [];
                  return CategoryExpansionTile(
                    category: item,
                    subCategories: subs,
                    onEdit: () => _showCategoryForm(
                      ctx,
                      categoryId: item.id,
                      existing: item,
                    ),
                    onDelete: () => _confirmDelete(ctx, item.id),
                    onAddSub: () => _showCategoryForm(ctx, parentId: item.id),
                    onEditSub: (sub) => _showCategoryForm(
                      ctx,
                      categoryId: sub.id,
                      parentId: item.id,
                      existing: sub,
                    ),
                    onDeleteSub: (sub) => _confirmDelete(ctx, sub.id),
                  );
                },
                newPageProgressIndicatorBuilder: (_) => Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                noItemsFoundIndicatorBuilder: (_) => Center(
                  child: Text(
                    'admin_categories.empty'.tr(),
                    style: TextStyles.cairo16BlackMedium,
                  ),
                ),
                firstPageErrorIndicatorBuilder: (_) => ErrorRetryWidget(
                  onRetry: () => context
                      .read<CategoriesCubit>()
                      .categoriesPagingController
                      .refresh(),
                ),
                newPageErrorIndicatorBuilder: (_) => ErrorRetryWidget(
                  onRetry: () => context
                      .read<CategoriesCubit>()
                      .categoriesPagingController
                      .retryLastFailedRequest(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'admin_categories.title'.tr(),
            style: TextStyles.cairo22DarkBlueBold,
          ),
          AppTextButton(
            text: 'admin_categories.add_main'.tr(),
            onPressed: () => _showCategoryForm(context),
            textStyle: TextStyles.cairo14WhiteBold,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            buttonMinSize: const Size(0, 0),
            borderRadius: 8,
          ),
        ],
      ),
    );
  }
}
