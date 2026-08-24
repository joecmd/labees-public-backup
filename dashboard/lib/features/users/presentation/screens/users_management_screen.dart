import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_stat_card.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';
import 'package:labees_dashboard/core/widgets/app_table_pagination_row.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/features/users/data/models/admin_user_model.dart';
import 'package:labees_dashboard/features/users/data/models/user_stats_model.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';
import 'package:labees_dashboard/features/users/presentation/screens/add_new_user_screen.dart';
import 'package:labees_dashboard/features/users/presentation/screens/customer_details_screen.dart';
import 'package:labees_dashboard/features/users/presentation/screens/admin_details_screen.dart';
import 'package:labees_dashboard/features/users/presentation/screens/vendor_details_screen.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/user_audit_dialog.dart';
import 'package:labees_dashboard/features/vendor_invitations/presentation/vendor_invitations_screen.dart';

class UsersManagementScreen extends StatefulWidget {
  const UsersManagementScreen({super.key});

  static const String routePath = '/admin/users';

  @override
  State<UsersManagementScreen> createState() => _UsersManagementScreenState();
}

class _UsersManagementScreenState extends State<UsersManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<UsersCubit>();
      cubit.fetchUserStats();
      cubit.loadUsersPage(1);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    context.read<UsersCubit>().fetchUsers(
      search: value.trim().isEmpty ? null : value.trim(),
    );
  }

  void _onUserTap(AdminUserModel user) {
    if (user.role == UserRole.brandOwner && user.accountStatus != 'active') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This vendor is inactive. Approve the designer request before opening the store.',
          ),
        ),
      );
      return;
    }
    switch (user.role) {
      case UserRole.brandOwner:
        context.push(VendorDetailsScreen.routePath, extra: user.id);
      case UserRole.brandMember:
        context.push(AdminDetailsScreen.routePath, extra: user.id);
      case UserRole.customer:
        context.push(CustomerDetailsScreen.routePath, extra: user.id);
      case UserRole.admin:
        // Admins open the dedicated admin edit screen (name/email/role/password).
        context.push(AdminDetailsScreen.routePath, extra: user.id);
      case UserRole.superAdmin:
        // super_admin is out of scope — not editable from the dashboard.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Super admin accounts cannot be edited here.'),
          ),
        );
    }
  }

  /// "Modify" from the 3-dots menu — same destination as tapping the row.
  void _onModify(AdminUserModel user) => _onUserTap(user);

  void _confirmDeleteUser(AdminUserModel user) {
    final cubit = context.read<UsersCubit>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Delete User', style: TextStyles.cairo18DarkBlueBold),
        content: Text(
          'Are you sure you want to delete "${user.fullName}"? '
          'This permanently removes the account and cannot be undone.',
          style: TextStyles.cairo14greyBlueRegular,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              cubit.deleteUser(userId: user.id, role: user.role);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSuspension(AdminUserModel user) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final suspended = !user.isSuspended;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            suspended ? 'users.suspend'.tr() : 'users.reactivate'.tr(),
            style: TextStyles.cairo18DarkBlueBold,
          ),
          content: Form(
            key: formKey,
            child: SizedBox(
              width: 440.w,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (suspended
                            ? 'users.suspend_confirm'
                            : 'users.reactivate_confirm')
                        .tr(namedArgs: {'name': user.fullName}),
                    style: TextStyles.cairo14greyBlueRegular,
                  ),
                  if (suspended) ...[
                    Gap(16.h),
                    AppTextFormField(
                      controller: reasonController,
                      hintText: 'users.suspension_reason'.tr(),
                      maxLines: 3,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'users.reason_required'.tr()
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('common.cancel'.tr()),
            ),
            TextButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                Navigator.of(dialogContext).pop();
                context.read<UsersCubit>().setUserSuspension(
                  userId: user.id,
                  suspended: suspended,
                  reason: suspended ? reasonController.text : null,
                );
              },
              child: Text(
                suspended ? 'users.suspend'.tr() : 'users.reactivate'.tr(),
                style: TextStyle(
                  color: suspended
                      ? AppColors.redColor
                      : AppColors.approvedBadgeText,
                ),
              ),
            ),
          ],
        ),
      );
    } finally {
      reasonController.dispose();
    }
  }

  void _showAudit(AdminUserModel user) {
    context.read<UsersCubit>().fetchUserAudit(user.id);
    showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<UsersCubit>(),
        child: UserAuditDialog(userName: user.fullName),
      ),
    );
  }

  Future<void> _confirmRoleChange(AdminUserModel user) async {
    final nextRole = user.role == UserRole.admin
        ? UserRole.customer
        : UserRole.admin;
    final from = _roleLabel(user.role);
    final to = _roleLabel(nextRole);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'users.change_role'.tr(),
          style: TextStyles.cairo18DarkBlueBold,
        ),
        content: Text(
          'users.role_change_confirm'.tr(
            namedArgs: {'name': user.fullName, 'from': from, 'to': to},
          ),
          style: TextStyles.cairo14greyBlueRegular,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('common.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<UsersCubit>().updateUserRole(user.id, nextRole);
            },
            child: Text('common.update'.tr()),
          ),
        ],
      ),
    );
  }

  List<AppTableColumn<AdminUserModel>> get _columns => [
    AppTableColumn<AdminUserModel>(
      label: 'NAME',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 3,
      cellBuilder: (item) => Row(
        children: [
          Container(
            width: 39.w,
            height: 39.w,
            decoration: BoxDecoration(
              color: _avatarColor(item.role),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              _initials(item.fullName),
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 13.sp,
                fontWeight: FontWeightHelper.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              item.fullName,
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 13.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.mainDarkBlueColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),
    AppTableColumn<AdminUserModel>(
      label: 'USER TYPE',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (item) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            color: _badgeBgColor(item.role),
            borderRadius: BorderRadius.circular(10.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            _roleLabel(item.role),
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 11.sp,
              fontWeight: FontWeightHelper.bold,
              color: _badgeTextColor(item.role),
            ),
          ),
        ),
      ),
    ),
    AppTableColumn<AdminUserModel>(
      label: 'EMAIL/PHONE',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 3,
      cellBuilder: (item) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            item.email,
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 11.sp,
              fontWeight: FontWeightHelper.bold,
              color: AppColors.mainDarkBlueColor,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          if (item.phoneNumber != null)
            Text(
              item.phoneNumber!,
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 11.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.greyBlueColor,
              ),
            ),
        ],
      ),
    ),
    AppTableColumn<AdminUserModel>(
      label: 'JOIN DATE',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (item) => Text(
        _formatDate(item.createdAt),
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 11.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    ),
    AppTableColumn<AdminUserModel>(
      label: 'STATUS',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 2,
      cellBuilder: (item) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: item.isSuspended || item.accountStatus != 'active'
                ? AppColors.rejectedBadgeBg
                : AppColors.approvedBadgeBg,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            item.isSuspended
                ? 'users.suspended'.tr()
                : item.accountStatus == 'active'
                ? 'users.active'.tr()
                : 'Inactive',
            style: TextStyles.cairo12DarkBlueRegular.copyWith(
              color: item.isSuspended || item.accountStatus != 'active'
                  ? AppColors.rejectedBadgeText
                  : AppColors.approvedBadgeText,
              fontWeight: FontWeightHelper.bold,
            ),
          ),
        ),
      ),
    ),
    AppTableColumn<AdminUserModel>(
      label: '',
      headerStyle: TextStyles.cairo14DarkBlueBold,
      flex: 1,
      cellBuilder: (item) => Align(
        alignment: Alignment.centerRight,
        child: PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            size: 20.sp,
            color: AppColors.mainDarkBlueColor,
          ),
          tooltip: 'Actions',
          onSelected: (value) {
            if (value == 'modify') {
              _onModify(item);
            } else if (value == 'delete') {
              _confirmDeleteUser(item);
            } else if (value == 'suspension') {
              _confirmSuspension(item);
            } else if (value == 'audit') {
              _showAudit(item);
            } else if (value == 'role') {
              _confirmRoleChange(item);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem<String>(value: 'modify', child: Text('Modify')),
            PopupMenuItem<String>(
              value: 'suspension',
              child: Text(
                item.isSuspended
                    ? 'users.reactivate'.tr()
                    : 'users.suspend'.tr(),
                style: item.isSuspended
                    ? null
                    : const TextStyle(color: Colors.red),
              ),
            ),
            PopupMenuItem<String>(
              value: 'audit',
              child: Text('users.audit_history'.tr()),
            ),
            if (item.role == UserRole.customer || item.role == UserRole.admin)
              PopupMenuItem<String>(
                value: 'role',
                child: Text('users.change_role'.tr()),
              ),
            // Delete only for roles with a backend delete endpoint.
            if (context.read<UsersCubit>().canDeleteRole(item.role))
              const PopupMenuItem<String>(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersCubit, UsersState>(
      listenWhen: (_, curr) => curr.maybeWhen(
        deleteUserSuccess: () => true,
        deleteUserError: (_) => true,
        suspensionSuccess: (_) => true,
        suspensionError: (_) => true,
        roleUpdateSuccess: () => true,
        roleUpdateError: (_) => true,
        orElse: () => false,
      ),
      listener: (context, state) => state.whenOrNull(
        deleteUserSuccess: () => ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('User deleted'))),
        deleteUserError: (message) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message))),
        suspensionSuccess: (_) =>
            AppNotifications.showSuccess(context, 'users.status_updated'.tr()),
        suspensionError: (message) =>
            AppNotifications.showError(context, message),
        roleUpdateSuccess: () =>
            AppNotifications.showSuccess(context, 'users.role_updated'.tr()),
        roleUpdateError: (message) =>
            AppNotifications.showError(context, message),
      ),
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              SizedBox(height: 52.h),
              _buildStatCardsSection(),
              SizedBox(height: 52.h),
              _buildUsersTableCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Users Management',
          style: TextStyle(
            fontFamily: FontFamilyHelper.changa,
            fontSize: 30.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        Row(
          children: [
            AppTextButton(
              text: 'Invite Vendor',
              prefixIcon: Icon(
                Icons.mark_email_unread_outlined,
                size: 16.sp,
                color: Colors.white,
              ),
              onPressed: () => context.push(VendorInvitationsScreen.routePath),
              borderRadius: 8.r,
              buttonMinSize: const Size(0, 0),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              textStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 16.sp,
                fontWeight: FontWeightHelper.medium,
                color: Colors.white,
              ),
            ),
            Gap(12.w),
            AppTextButton(
              text: 'Add New Users',
              prefixIcon: Icon(Icons.add, size: 16.sp, color: Colors.white),
              onPressed: () => context.push(AddNewUserScreen.routePath),
              borderRadius: 8.r,
              buttonMinSize: const Size(0, 0),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              textStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 16.sp,
                fontWeight: FontWeightHelper.medium,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCardsSection() {
    return BlocBuilder<UsersCubit, UsersState>(
      buildWhen: (_, curr) => curr.maybeWhen(
        userStatsLoading: () => true,
        userStatsSuccess: (_) => true,
        userStatsError: (_) => true,
        orElse: () => false,
      ),
      builder: (context, state) => state.maybeWhen(
        userStatsLoading: () => _buildStatCards(null),
        userStatsSuccess: (stats) => _buildStatCards(stats),
        userStatsError: (message) => SizedBox(
          height: 120.h,
          child: ErrorRetryWidget(
            message: message,
            onRetry: () => context.read<UsersCubit>().fetchUserStats(),
          ),
        ),
        orElse: () => _buildStatCards(null),
      ),
    );
  }

  Widget _buildStatCards(UserStatsModel? stats) {
    return Wrap(
      spacing: 16.w,
      runSpacing: 16.h,
      children: [
        SizedBox(
          width: 245.w,
          child: AppStatCard(
            expand: false,
            iconBgColor: AppColors.mainDarkBlueColor,
            borderRadius: 10.r,
            iconWidget: const Icon(
              Icons.people_outlined,
              color: Colors.white,
              size: 28,
            ),
            title: 'Total Customers',
            value: stats != null ? _formatCount(stats.totalCustomers) : '—',
          ),
        ),
        SizedBox(
          width: 245.w,
          child: AppStatCard(
            expand: false,
            iconBgColor: AppColors.mainDarkBlueColor,
            borderRadius: 10.r,
            iconWidget: const Icon(
              Icons.store_outlined,
              color: Colors.white,
              size: 28,
            ),
            title: 'Total Vendors',
            value: stats != null ? _formatCount(stats.totalBrandOwners) : '—',
          ),
        ),
        SizedBox(
          width: 245.w,
          child: AppStatCard(
            expand: false,
            iconBgColor: AppColors.mainDarkBlueColor,
            borderRadius: 10.r,
            iconWidget: const Icon(
              Icons.admin_panel_settings_outlined,
              color: Colors.white,
              size: 28,
            ),
            title: 'users.total_admins'.tr(),
            value: stats != null ? _formatCount(stats.totalAdmins) : '—',
          ),
        ),
        SizedBox(
          width: 245.w,
          child: AppStatCard(
            expand: false,
            iconBgColor: AppColors.rejectedBadgeText,
            borderRadius: 10.r,
            iconWidget: const Icon(
              Icons.block_outlined,
              color: Colors.white,
              size: 28,
            ),
            title: 'users.suspended_users'.tr(),
            value: stats != null ? _formatCount(stats.suspendedUsers) : '—',
          ),
        ),
        SizedBox(
          width: 245.w,
          child: AppStatCard(
            expand: false,
            iconBgColor: AppColors.greyBlueColor,
            borderRadius: 10.r,
            iconWidget: const Icon(
              Icons.person_add_outlined,
              color: Colors.white,
              size: 28,
            ),
            title: 'users.new_registrations'.tr(),
            value: stats != null ? _formatCount(stats.newRegistrations) : '—',
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTableCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Gap(24.h),
          _buildSearchRow(),
          Gap(24.h),
          BlocBuilder<UsersCubit, UsersState>(
            buildWhen: (_, curr) =>
                curr is UsersListLoading ||
                curr is UsersListSuccess ||
                curr is UsersListError,
            builder: (context, state) {
              final cubit = context.read<UsersCubit>();
              return state.maybeWhen(
                usersError: (message) => AppTable<AdminUserModel>(
                  columns: _columns,
                  items: const [],
                  shrinkWrap: true,
                  showOuterBorder: false,
                  headerHeight: 72.h,
                  rowDividerColor: AppColors.greyColor.withValues(alpha: 0.2),
                  emptyWidget: ErrorRetryWidget(
                    message: message,
                    onRetry: () => cubit.fetchUsers(
                      search: _searchController.text.trim().isEmpty
                          ? null
                          : _searchController.text.trim(),
                    ),
                  ),
                ),
                orElse: () => AppTable<AdminUserModel>(
                  columns: _columns,
                  items: state.maybeWhen(
                    usersSuccess: (users) => users,
                    orElse: () => const [],
                  ),
                  shrinkWrap: true,
                  showOuterBorder: false,
                  isLoading: state is UsersListLoading,
                  onRowTap: _onUserTap,
                  headerHeight: 72.h,
                  rowDividerColor: AppColors.greyColor.withValues(alpha: 0.2),
                  emptyWidget: Text(
                    'No users found',
                    style: TextStyles.cairo14greyBlueRegular,
                  ),
                  paginationWidget: AppTablePaginationRow(
                    currentPage: cubit.usersPage,
                    totalPages: cubit.usersTotalPages,
                    onPageChanged: cubit.loadUsersPage,
                    resultsLabel:
                        'Showing page ${cubit.usersPage} of ${cubit.usersTotalPages}',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Container(
            width: 400.w,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.mainDarkBlueColor),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: AppTextFormField(
              hintText: 'Search Users By Name, E-mail....',
              controller: _searchController,
              validator: (_) => null,
              inputStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 13.sp,
                color: AppColors.mainDarkBlueColor,
              ),
              hintStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 12.sp,
                color: AppColors.greyBlueColor,
              ),
              preffixIcon: Icons.search,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                vertical: 10.h,
                horizontal: 2.w,
              ),
              onFieldSubmitted: _onSearch,
              onTextChangingStops: _onSearch,
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(count % 1000 == 0 ? 0 : 1)}k';
    }
    return count.toString();
  }

  Color _avatarColor(UserRole role) => switch (role) {
    UserRole.brandOwner => const Color(0xFF932DEA),
    UserRole.brandMember => const Color(0xFF00897B),
    UserRole.customer => const Color(0xFF2D4ABB),
    UserRole.admin => const Color(0xFF597298),
    UserRole.superAdmin => const Color(0xFF597298),
  };

  Color _badgeBgColor(UserRole role) => switch (role) {
    UserRole.brandOwner => const Color(0xFFF3E8FF),
    UserRole.brandMember => const Color(0xFFE0F2F1),
    UserRole.customer => const Color(0xFFDBEAFE),
    UserRole.admin => const Color(0x80597298),
    UserRole.superAdmin => const Color(0x80597298),
  };

  Color _badgeTextColor(UserRole role) => switch (role) {
    UserRole.brandOwner => const Color(0xFF6C30AD),
    UserRole.brandMember => const Color(0xFF00695C),
    UserRole.customer => const Color(0xFF1433B1),
    UserRole.admin => AppColors.mainDarkBlueColor,
    UserRole.superAdmin => AppColors.mainDarkBlueColor,
  };

  String _roleLabel(UserRole role) => switch (role) {
    UserRole.brandOwner => 'users.brand_owner'.tr(),
    UserRole.brandMember => 'Legacy account',
    UserRole.customer => 'Customer',
    UserRole.admin => 'Admin',
    UserRole.superAdmin => 'Legacy account',
  };
}
