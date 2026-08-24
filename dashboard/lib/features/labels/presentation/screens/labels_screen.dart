import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/features/labels/data/models/label_model.dart';
import 'package:labees_dashboard/features/labels/presentation/cubits/labels_cubit.dart';
import 'package:labees_dashboard/features/labels/presentation/cubits/labels_state.dart';

class LabelsScreen extends StatelessWidget {
  static const String routePath = '/vendor/labels';

  const LabelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.instance<LabelsCubit>()..loadLabels(),
      child: const _LabelsView(),
    );
  }
}

class _LabelsView extends StatefulWidget {
  const _LabelsView();

  @override
  State<_LabelsView> createState() => _LabelsViewState();
}

class _LabelsViewState extends State<_LabelsView> {
  final TextEditingController _addController = TextEditingController();

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  void _addLabel(BuildContext context) {
    final name = _addController.text.trim();
    if (name.isEmpty) {
      AppNotifications.showError(context, 'labels.name_required'.tr());
      return;
    }
    context.read<LabelsCubit>().createLabel(name);
    _addController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<LabelsCubit, LabelsState>(
        listenWhen: (_, c) => c is LabelsSaved || c is LabelsSaveError,
        listener: (ctx, state) {
          if (state is LabelsSaved) {
            AppNotifications.showSuccess(ctx, 'labels.saved'.tr());
          } else if (state is LabelsSaveError) {
            AppNotifications.showError(ctx, state.message);
          }
        },
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context),
              _addRow(context),
              Expanded(child: _content(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('labels.title'.tr(), style: TextStyles.cairo22DarkBlueBold),
          Gap(4.h),
          Text(
            'labels.subtitle'.tr(),
            style: TextStyles.cairo14greyBlueRegular,
          ),
        ],
      ),
    );
  }

  Widget _addRow(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Row(
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420.w),
              child: TextField(
                controller: _addController,
                onSubmitted: (_) => _addLabel(context),
                decoration: InputDecoration(
                  hintText: 'labels.add_hint'.tr(),
                  hintStyle: TextStyles.cairo14greyBlueRegular,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
            ),
          ),
          Gap(12.w),
          IconButton(
            tooltip: 'labels.add'.tr(),
            icon: Icon(
              Icons.add_circle,
              color: AppColors.mainDarkBlueColor,
              size: 32.sp,
            ),
            onPressed: () => _addLabel(context),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, LabelsState state) {
    if (state is LabelsError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('labels.load_error'.tr(),
                style: TextStyles.cairo16BlackBold),
            Gap(12.h),
            ElevatedButton(
              onPressed: () => context.read<LabelsCubit>().loadLabels(),
              child: Text('labels.retry'.tr()),
            ),
          ],
        ),
      );
    }
    if (state is LabelsSuccess) {
      final labels = state.labels;
      if (labels.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('labels.empty_title'.tr(),
                  style: TextStyles.cairo20DarkBlueBold),
              Gap(6.h),
              Text('labels.empty_subtitle'.tr(),
                  style: TextStyles.cairo14greyBlueRegular),
            ],
          ),
        );
      }
      return ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        itemCount: labels.length,
        separatorBuilder: (_, __) => Gap(12.h),
        itemBuilder: (ctx, i) => _labelCard(ctx, labels[i]),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }

  Widget _labelCard(BuildContext context, LabelModel label) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border:
            Border.all(color: AppColors.greyBlueColor.withValues(alpha: 0.2)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          Icon(Icons.sell_outlined,
              color: AppColors.mainDarkBlueColor, size: 20.sp),
          Gap(12.w),
          Expanded(
            child: Text(label.name, style: TextStyles.cairo16BlackBold),
          ),
          IconButton(
            tooltip: 'labels.rename'.tr(),
            icon: Icon(Icons.edit, color: AppColors.mainDarkBlueColor),
            onPressed: () => _renameDialog(context, label),
          ),
          IconButton(
            tooltip: 'labels.delete'.tr(),
            icon: Icon(Icons.delete, color: AppColors.redColor),
            onPressed: () => _confirmDelete(context, label.id),
          ),
        ],
      ),
    );
  }

  void _renameDialog(BuildContext context, LabelModel label) {
    final cubit = context.read<LabelsCubit>();
    final controller = TextEditingController(text: label.name);
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text('labels.rename'.tr()),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: 'labels.add_hint'.tr()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: Text('labels.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(dCtx);
              cubit.updateLabel(label.id, name);
            },
            child: Text('labels.save'.tr()),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    final cubit = context.read<LabelsCubit>();
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text('labels.delete_title'.tr()),
        content: Text('labels.delete_hint'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: Text('labels.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              cubit.deleteLabel(id);
            },
            child: Text(
              'labels.delete'.tr(),
              style: TextStyle(color: AppColors.redColor),
            ),
          ),
        ],
      ),
    );
  }
}
