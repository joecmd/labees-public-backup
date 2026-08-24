import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/features/users/data/models/user_audit_model.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';

class UserAuditDialog extends StatelessWidget {
  final String userName;

  const UserAuditDialog({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: Row(
        children: [
          Expanded(
            child: Text(
              '${'users.audit_history'.tr()} - $userName',
              style: TextStyles.cairo18DarkBlueBold,
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: SizedBox(
        width: 620.w,
        height: 420.h,
        child: BlocBuilder<UsersCubit, UsersState>(
          buildWhen: (_, state) => state.maybeWhen(
            auditLoading: () => true,
            auditSuccess: (_) => true,
            auditError: (_) => true,
            orElse: () => false,
          ),
          builder: (context, state) => state.maybeWhen(
            auditLoading: () => const Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            auditError: (message) =>
                Center(child: Text(message, style: TextStyles.cairo14RedBold)),
            auditSuccess: (audit) => audit.isEmpty
                ? Center(
                    child: Text(
                      'users.audit_empty'.tr(),
                      style: TextStyles.cairo14greyBlueRegular,
                    ),
                  )
                : ListView.separated(
                    itemCount: audit.length,
                    separatorBuilder: (_, _) =>
                        Divider(color: AppColors.offWhiteColor, height: 24.h),
                    itemBuilder: (_, index) => _AuditEntry(audit[index]),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _AuditEntry extends StatelessWidget {
  final UserAuditModel entry;

  const _AuditEntry(this.entry);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34.r,
          height: 34.r,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.sidebarActiveItemBg,
          ),
          child: Icon(_icon, size: 17.sp, color: AppColors.mainDarkBlueColor),
        ),
        Gap(12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_label, style: TextStyles.cairo14DarkBlueBold),
              Text(
                '${entry.actorName} - ${DateFormat('dd MMM yyyy, HH:mm').format(entry.createdAt.toLocal())}',
                style: TextStyles.cairo12greyBlueRegular,
              ),
              if (_detail.isNotEmpty) ...[
                Gap(3.h),
                Text(_detail, style: TextStyles.cairo12DarkBlueRegular),
              ],
            ],
          ),
        ),
      ],
    );
  }

  IconData get _icon => switch (entry.action) {
    'suspended' => Icons.block_outlined,
    'reactivated' => Icons.check_circle_outline,
    'role_changed' => Icons.manage_accounts_outlined,
    'password_reset' => Icons.password_outlined,
    _ => Icons.edit_outlined,
  };

  String get _label => switch (entry.action) {
    'suspended' => 'users.audit_suspended'.tr(),
    'reactivated' => 'users.audit_reactivated'.tr(),
    'role_changed' => 'users.audit_role_changed'.tr(),
    'password_reset' => 'users.audit_password_reset'.tr(),
    _ => 'users.audit_profile_updated'.tr(),
  };

  String get _detail {
    final reason = entry.details?['reason'];
    if (reason is String && reason.isNotEmpty) return reason;
    final from = entry.details?['from'];
    final to = entry.details?['to'];
    if (from != null && to != null) return '$from -> $to';
    final fields = entry.details?['fields'];
    if (fields is List) return fields.join(', ');
    return '';
  }
}
