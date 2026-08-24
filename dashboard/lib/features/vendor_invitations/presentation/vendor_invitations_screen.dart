import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/features/vendor_invitations/data/vendor_invitation_model.dart';
import 'package:labees_dashboard/features/vendor_invitations/presentation/vendor_invitations_cubit.dart';

class VendorInvitationsScreen extends StatefulWidget {
  const VendorInvitationsScreen({super.key});

  static const routePath = '/admin/vendor-invitations';

  @override
  State<VendorInvitationsScreen> createState() =>
      _VendorInvitationsScreenState();
}

class _VendorInvitationsScreenState extends State<VendorInvitationsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(text: '+974 ');

  @override
  void initState() {
    super.initState();
    context.read<VendorInvitationsCubit>().load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final success = await context.read<VendorInvitationsCubit>().create(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
    );
    if (!success || !mounted) return;
    _nameController.clear();
    _emailController.clear();
    _phoneController.text = '+974 ';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: BlocConsumer<VendorInvitationsCubit, VendorInvitationsState>(
        listenWhen: (previous, current) =>
            previous.error != current.error && current.error != null,
        listener: (context, state) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.error!))),
        builder: (context, state) => SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Designer Applications & Invitations',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.changa,
                  fontSize: 30.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              Gap(8.h),
              Text(
                'Review email-verified designer applications below, or invite a vendor directly by email and Qatar phone. Invited vendors verify their SMS code and create their own password.',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 14.sp,
                  color: AppColors.greyBlueColor,
                ),
              ),
              Gap(28.h),
              _buildApplications(state),
              Gap(32.h),
              _buildForm(state),
              if (state.created != null) ...[
                Gap(20.h),
                _buildCreatedLink(state.created!),
              ],
              Gap(32.h),
              _buildInvitations(state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApplications(VendorInvitationsState state) {
    final pending = state.applications
        .where((application) => application.status == 'pending')
        .toList();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.greyColor.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Designer sign-up requests',
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 20.sp,
              fontWeight: FontWeightHelper.bold,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          Gap(6.h),
          const Text(
            'Verified applicants cannot log in until you approve them. Approval creates an empty starter brand and sends them to brand setup on first login.',
          ),
          Gap(16.h),
          if (state.loading)
            const Center(child: CircularProgressIndicator())
          else if (pending.isEmpty)
            const Text('No applications are waiting for review.')
          else
            ...pending.map(
              (application) => _applicationRow(application, state),
            ),
          if (state.applications.any((item) => item.status != 'pending')) ...[
            Gap(18.h),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('Reviewed applications'),
              children: state.applications
                  .where((item) => item.status != 'pending')
                  .map((item) => _applicationRow(item, state))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _applicationRow(
    VendorApplicationModel application,
    VendorInvitationsState state,
  ) {
    final pending = application.status == 'pending';
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.greyColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Wrap(
        spacing: 18.w,
        runSpacing: 8.h,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 170.w,
            child: Text(
              application.fullName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(width: 220.w, child: SelectableText(application.email)),
          SizedBox(
            width: 140.w,
            child: Text(application.phoneNumber ?? 'Email verified'),
          ),
          SizedBox(
            width: 130.w,
            child: Text(
              application.licenseNumber?.isNotEmpty == true
                  ? application.licenseNumber!
                  : 'No license supplied',
            ),
          ),
          Chip(label: Text(application.verificationMethod.toUpperCase())),
          Chip(label: Text(application.status.toUpperCase())),
          if (pending) ...[
            FilledButton.icon(
              onPressed: state.submitting
                  ? null
                  : () => context
                        .read<VendorInvitationsCubit>()
                        .approveApplication(application.id),
              icon: const Icon(Icons.check),
              label: const Text('Approve'),
            ),
            OutlinedButton.icon(
              onPressed: state.submitting
                  ? null
                  : () => _rejectApplication(application),
              icon: const Icon(Icons.close),
              label: const Text('Reject'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _rejectApplication(VendorApplicationModel application) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Reject ${application.fullName}?'),
        content: TextField(
          controller: controller,
          maxLength: 500,
          decoration: const InputDecoration(
            labelText: 'Reason (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || !mounted) return;
    await context.read<VendorInvitationsCubit>().rejectApplication(
      application.id,
      reason,
    );
  }

  Widget _buildForm(VendorInvitationsState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border.all(color: AppColors.greyColor.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Form(
        key: _formKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fieldWidth = constraints.maxWidth >= 900
                ? (constraints.maxWidth - 32.w) / 3
                : constraints.maxWidth;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create invitation',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 20.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                Gap(18.h),
                Wrap(
                  spacing: 16.w,
                  runSpacing: 16.h,
                  children: [
                    SizedBox(
                      width: fieldWidth,
                      child: TextFormField(
                        controller: _nameController,
                        decoration: _decoration('Full name'),
                        validator: (value) =>
                            value == null || value.trim().length < 2
                            ? 'Enter the vendor full name'
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _decoration('Required email'),
                        validator: (value) =>
                            value == null ||
                                !RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(value.trim())
                            ? 'Enter a valid email'
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: _decoration('Qatar phone (+974 XXXXXXXX)'),
                        validator: (value) {
                          final normalized = value?.replaceAll(
                            RegExp(r'[\s()-]'),
                            '',
                          );
                          return normalized == null ||
                                  !RegExp(r'^\+974\d{8}$').hasMatch(normalized)
                              ? 'Use +974 followed by 8 digits'
                              : null;
                        },
                      ),
                    ),
                  ],
                ),
                Gap(20.h),
                FilledButton.icon(
                  onPressed: state.submitting ? null : _create,
                  icon: state.submitting
                      ? SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_outlined),
                  label: Text(
                    state.submitting ? 'Creating…' : 'Create activation link',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.mainDarkBlueColor,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 16.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
  );

  Widget _buildCreatedLink(CreatedVendorInvitation created) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.approvedBadgeBg,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Invitation created — copy and send this link to the vendor',
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontWeight: FontWeightHelper.bold,
              color: AppColors.approvedBadgeText,
            ),
          ),
          Gap(10.h),
          Row(
            children: [
              Expanded(child: SelectableText(created.activationUrl)),
              IconButton(
                tooltip: 'Copy activation link',
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: created.activationUrl),
                  );
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Activation link copied')),
                  );
                },
                icon: const Icon(Icons.copy_outlined),
              ),
            ],
          ),
          Text('Expires: ${_formatDateTime(created.expiresAt)}'),
        ],
      ),
    );
  }

  Widget _buildInvitations(VendorInvitationsState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.greyColor.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Invitation history',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 20.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              IconButton(
                tooltip: 'Refresh',
                onPressed: state.loading
                    ? null
                    : context.read<VendorInvitationsCubit>().load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          Gap(14.h),
          if (state.loading)
            const Center(child: CircularProgressIndicator())
          else if (state.invitations.isEmpty)
            const Text('No vendor invitations yet.')
          else
            ...state.invitations.map(_buildInvitationRow),
        ],
      ),
    );
  }

  Widget _buildInvitationRow(VendorInvitationModel invitation) {
    final pending = invitation.status == 'pending';
    final expired = invitation.expiresAt.isBefore(DateTime.now());
    final displayStatus = pending && expired ? 'expired' : invitation.status;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.greyColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              invitation.fullName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(flex: 3, child: SelectableText(invitation.email)),
          Expanded(flex: 2, child: SelectableText(invitation.phoneNumber)),
          Expanded(flex: 2, child: Text(displayStatus.toUpperCase())),
          Expanded(flex: 2, child: Text(_formatDateTime(invitation.expiresAt))),
          if (pending && !expired)
            TextButton(
              onPressed: () =>
                  context.read<VendorInvitationsCubit>().revoke(invitation.id),
              child: const Text('Revoke'),
            )
          else
            const SizedBox(width: 72),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}
