import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/users/data/models/admin_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_admin_request_model.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/admin_info_card.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/vendor_details_header_widgets.dart';

/// Screen: Admin – role-agnostic account details / edit.
///
/// Store staff are displayed read-only because their role and store membership
/// are managed through the owning brand. Admin accounts retain the existing
/// edit flow.
class AdminDetailsScreen extends StatefulWidget {
  const AdminDetailsScreen({super.key, required this.userId});

  final String userId;

  static const String routePath = '/admin/admin-details';

  @override
  State<AdminDetailsScreen> createState() => _AdminDetailsScreenState();
}

class _AdminDetailsScreenState extends State<AdminDetailsScreen> {
  bool _isEditing = false;
  AdminDetailModel? _loadedProfile;
  UserRole? _selectedRole;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _passwordCtrl = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsersCubit>().fetchAdminDetail(widget.userId);
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _onEditTap() {
    if (_loadedProfile != null) {
      _nameCtrl.text = _loadedProfile!.fullName;
      _emailCtrl.text = _loadedProfile!.email;
      _passwordCtrl.clear();
      _selectedRole = _loadedProfile!.role;
    }
    setState(() => _isEditing = true);
  }

  void _onCancelTap() => setState(() {
    _isEditing = false;
    _selectedRole = _loadedProfile?.role;
    _passwordCtrl.clear();
  });

  void _onSaveTap() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final password = _passwordCtrl.text.trim();
    final request = UpdateAdminRequestModel(
      fullName: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      password: password.isEmpty ? null : password,
      role: _selectedRole,
    );
    context.read<UsersCubit>().saveAdmin(widget.userId, request);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersCubit, UsersState>(
      listenWhen: (_, curr) =>
          curr is AdminProfileSuccess ||
          curr is SaveAdminSuccess ||
          curr is SaveAdminError,
      listener: (context, state) {
        state.whenOrNull(
          adminProfileSuccess: (profile) {
            _loadedProfile = profile;
          },
          saveAdminSuccess: () {
            AppNotifications.showSuccess(context, 'Admin saved successfully');
            setState(() => _isEditing = false);
          },
          saveAdminError: (message) {
            AppNotifications.showError(context, message);
          },
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 40.h),
              _buildInfoCard(),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return BlocBuilder<UsersCubit, UsersState>(
      buildWhen: (_, curr) =>
          curr is AdminProfileLoading ||
          curr is AdminProfileSuccess ||
          curr is AdminProfileError ||
          curr is SaveAdminLoading ||
          curr is SaveAdminSuccess ||
          curr is SaveAdminError,
      builder: (context, state) {
        final profile = state.maybeWhen(
          adminProfileSuccess: (p) => p,
          orElse: () => _loadedProfile,
        );
        final isSaving = state is SaveAdminLoading;
        final isStoreStaff = profile?.role == UserRole.brandMember;
        final detailLabel = isStoreStaff
            ? 'Store Staff Details'
            : 'Admin Details';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'User Management / ',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 14.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                  TextSpan(
                    text: detailLabel,
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 16.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          profile?.fullName ?? 'Account Details',
                          style: TextStyle(
                            fontFamily: FontFamilyHelper.changa,
                            fontSize: 25.sp,
                            fontWeight: FontWeightHelper.bold,
                            color: AppColors.mainDarkBlueColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      VendorDetailsStatusBadge(
                        label: _isEditing ? 'Editing' : 'Active',
                        bgColor: _isEditing
                            ? AppColors.greyBlueColor.withValues(alpha: 0.2)
                            : AppColors.approvedBadgeBg,
                        textColor: _isEditing
                            ? AppColors.mainDarkBlueColor
                            : const Color(0xFF115915),
                      ),
                    ],
                  ),
                ),
                if (_isEditing && !isStoreStaff) ...[
                  SizedBox(width: 10.w),
                  VendorDetailsOutlineButton(
                    label: 'Cancel',
                    icon: Icons.close,
                    textColor: AppColors.mainDarkBlueColor,
                    onTap: _onCancelTap,
                  ),
                  SizedBox(width: 10.w),
                  VendorDetailsFilledButton(
                    label: 'Save Changes',
                    icon: Icons.save_outlined,
                    bgColor: AppColors.mainDarkBlueColor,
                    onTap: _onSaveTap,
                    isLoading: isSaving,
                  ),
                ] else if (!isStoreStaff) ...[
                  SizedBox(width: 10.w),
                  VendorDetailsOutlineButton(
                    label: 'Edit Admin',
                    icon: Icons.edit_outlined,
                    textColor: AppColors.mainDarkBlueColor,
                    onTap: _onEditTap,
                  ),
                ] else ...[
                  SizedBox(width: 10.w),
                  VendorDetailsStatusBadge(
                    label: 'Managed by store owner',
                    bgColor: AppColors.greyBlueColor.withValues(alpha: 0.15),
                    textColor: AppColors.mainDarkBlueColor,
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoCard() {
    return BlocBuilder<UsersCubit, UsersState>(
      buildWhen: (_, curr) =>
          curr is AdminProfileLoading ||
          curr is AdminProfileSuccess ||
          curr is AdminProfileError,
      builder: (context, state) {
        return state.maybeWhen(
          adminProfileLoading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          adminProfileError: (message) => ErrorRetryWidget(
            onRetry: () =>
                context.read<UsersCubit>().fetchAdminDetail(widget.userId),
          ),
          adminProfileSuccess: (profile) => Form(
            key: _formKey,
            child: AdminInfoCard(
              profile: profile,
              isEditing: _isEditing,
              nameCtrl: _nameCtrl,
              emailCtrl: _emailCtrl,
              passwordCtrl: _passwordCtrl,
              selectedRole: _selectedRole,
              onRoleSelected: (r) => setState(() => _selectedRole = r),
            ),
          ),
          orElse: () => const SizedBox.shrink(),
        );
      },
    );
  }
}
