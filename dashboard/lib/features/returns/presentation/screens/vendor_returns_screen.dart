import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/returns/data/models/vendor_issue_list_item_model.dart';
import 'package:labees_dashboard/features/returns/presentation/cubits/returns_cubit.dart';
import 'package:labees_dashboard/features/returns/presentation/cubits/returns_state.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_card.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_detail_card.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_filter_row.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_search_bar.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_status_badge.dart';

class VendorReturnsScreen extends StatefulWidget {
  const VendorReturnsScreen({super.key});

  static const String routePath = '/vendor/returns';

  @override
  State<VendorReturnsScreen> createState() => _VendorReturnsScreenState();
}

class _VendorReturnsScreenState extends State<VendorReturnsScreen> {
  VendorIssueListItemModel? _selectedIssue;
  IssueStatus? _filterStatus;
  IssueType? _filterType;
  String? _activeSearch;
  final TextEditingController _internalNoteController = TextEditingController();
  IssueStatus? _selectedUpdateStatus;

  @override
  void dispose() {
    _internalNoteController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Mirror the admin Process Returns screen's initial load (vendor endpoint).
      context.read<ReturnsCubit>().loadVendorIssues();
    });
  }

  void _onIssueSelected(VendorIssueListItemModel issue) {
    setState(() {
      _selectedIssue = issue;
      _selectedUpdateStatus = null;
      _internalNoteController.clear();
    });
    context.read<ReturnsCubit>().loadIssueDetail(issue.orderId, issue.id);
  }

  void _onSearchChanged(String query) {
    _activeSearch = query.isEmpty ? null : query;
    context.read<ReturnsCubit>().loadVendorIssues(
      search: _activeSearch,
      status: _filterStatus,
      type: _filterType,
    );
  }

  void _onStatusFilterChanged(IssueStatus? status) {
    setState(() => _filterStatus = status);
    context.read<ReturnsCubit>().loadVendorIssues(
      search: _activeSearch,
      status: status,
      type: _filterType,
    );
  }

  void _onTypeFilterChanged(IssueType? type) {
    setState(() => _filterType = type);
    context.read<ReturnsCubit>().loadVendorIssues(
      search: _activeSearch,
      status: _filterStatus,
      type: type,
    );
  }

  String _formatDate(DateTime dt) => DateFormat('MMM d, y').format(dt);

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReturnsCubit, ReturnsState>(
      listenWhen: (_, curr) => curr.maybeWhen(
        updateIssueStatusSuccess: () => true,
        updateIssueStatusError: (_) => true,
        orElse: () => false,
      ),
      listener: (context, state) {
        state.whenOrNull(
          updateIssueStatusSuccess: () {
            AppNotifications.showSuccess(
              context,
              'vendor_returns.status_success'.tr(),
            );
            if (_selectedIssue != null) {
              context.read<ReturnsCubit>().loadIssueDetail(
                _selectedIssue!.orderId,
                _selectedIssue!.id,
              );
              context.read<ReturnsCubit>().loadVendorIssues(
                search: _activeSearch,
                status: _filterStatus,
                type: _filterType,
              );
            }
            setState(() {
              _selectedUpdateStatus = null;
              _internalNoteController.clear();
            });
          },
          updateIssueStatusError: (message) =>
              AppNotifications.showError(context, message),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 30.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'returns.title'.tr(),
                style: TextStyle(
                  fontFamily: FontFamilyHelper.changa,
                  fontSize: 30.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              Gap(20.h),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final listPanel = Column(
                      children: [
                        ReturnSearchBar(onChanged: _onSearchChanged),
                        Gap(10.h),
                        ReturnFilterRow(
                          selectedStatus: _filterStatus,
                          selectedType: _filterType,
                          onStatusChanged: _onStatusFilterChanged,
                          onTypeChanged: _onTypeFilterChanged,
                        ),
                        Gap(14.h),
                        Expanded(child: _buildIssuesList()),
                      ],
                    );
                    if (constraints.maxWidth < 900) {
                      return Column(
                        children: [
                          SizedBox(height: 330.h, child: listPanel),
                          Gap(20.h),
                          Expanded(child: _buildDetailPanel()),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 310.w, child: listPanel),
                        Gap(25.w),
                        Expanded(child: _buildDetailPanel()),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIssuesList() {
    final cubit = context.read<ReturnsCubit>();
    return PagedListView<int, VendorIssueListItemModel>(
      pagingController: cubit.vendorIssuesPagingController,
      builderDelegate: PagedChildBuilderDelegate<VendorIssueListItemModel>(
        noItemsFoundIndicatorBuilder: (_) => Center(
          child: Text(
            'vendor_returns.empty'.tr(),
            style: TextStyles.cairo16GreyBlueRegular,
          ),
        ),
        firstPageErrorIndicatorBuilder: (_) => ErrorRetryWidget(
          message:
              cubit.vendorIssuesPagingController.error?.toString() ??
              'vendor_returns.issue_detail_error'.tr(),
          onRetry: () => cubit.vendorIssuesPagingController.refresh(),
        ),
        newPageErrorIndicatorBuilder: (_) => ErrorRetryWidget(
          message:
              cubit.vendorIssuesPagingController.error?.toString() ??
              'vendor_returns.issue_detail_error'.tr(),
          onRetry: () =>
              cubit.vendorIssuesPagingController.retryLastFailedRequest(),
        ),
        newPageProgressIndicatorBuilder: (_) => Center(
          child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor),
        ),
        itemBuilder: (context, issue, index) => GestureDetector(
          onTap: () => _onIssueSelected(issue),
          child: ReturnCard(
            customerName: issue.customer.fullName,
            orderNumber: '#${issue.ticketNumber}',
            productName: issue.productName ?? '',
            requestedDate: _formatDate(issue.createdAt),
            type: issue.type,
            status: issue.status,
            isSelected: _selectedIssue?.id == issue.id,
          ),
        ),
      ),
    );
  }

  Widget _buildDetailPanel() {
    return BlocBuilder<ReturnsCubit, ReturnsState>(
      buildWhen: (_, curr) => curr.maybeWhen(
        issueDetailLoading: () => true,
        issueDetailSuccess: (_) => true,
        issueDetailError: (_) => true,
        updateIssueStatusLoading: () => true,
        updateIssueStatusSuccess: () => true,
        orElse: () => false,
      ),
      builder: (context, state) {
        if (_selectedIssue == null) {
          return Center(
            child: Text(
              'returns.select_issue'.tr(),
              style: TextStyles.cairo16GreyBlueRegular,
            ),
          );
        }

        return state.maybeWhen(
          issueDetailLoading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          issueDetailError: (message) => ErrorRetryWidget(
            message: message,
            onRetry: () => context.read<ReturnsCubit>().loadIssueDetail(
              _selectedIssue!.orderId,
              _selectedIssue!.id,
            ),
          ),
          issueDetailSuccess: (issue) => SingleChildScrollView(
            child: Column(
              children: [
                ReturnDetailCard(
                  issue: issue,
                  customerName: _selectedIssue!.customer.fullName,
                ),
                _buildStatusAdvanceSection(issue.status),
              ],
            ),
          ),
          updateIssueStatusLoading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          orElse: () => const ReturnDetailCard(),
        );
      },
    );
  }

  Widget _buildStatusAdvanceSection(IssueStatus status) {
    final nextStatuses = _allowedNextStatuses(status);
    if (nextStatuses.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.only(bottom: 30.h),
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.offWhiteColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'returns.workflow'.tr(),
                style: TextStyles.cairo18BlackBold.copyWith(
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              const Spacer(),
              ReturnStatusBadge(status: status),
            ],
          ),
          Gap(12.h),
          DropdownButtonFormField<IssueStatus>(
            initialValue: _selectedUpdateStatus,
            decoration: InputDecoration(
              labelText: 'returns.move_issue_to'.tr(),
            ),
            items: nextStatuses
                .map(
                  (nextStatus) => DropdownMenuItem(
                    value: nextStatus,
                    child: Text(nextStatus.label),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _selectedUpdateStatus = value),
          ),
          Gap(12.h),
          AppTextFormField(
            controller: _internalNoteController,
            hintText: 'vendor_returns.decision_note_hint'.tr(),
            validator: (_) => null,
            maxLines: 3,
          ),
          Gap(14.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SizedBox(
              width: 170.w,
              child: AppTextButton(
                text: 'returns.update_issue'.tr(),
                onPressed: _selectedUpdateStatus == null
                    ? null
                    : _submitStatusUpdate,
                textStyle: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 14.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submitStatusUpdate() {
    final selectedStatus = _selectedUpdateStatus;
    final selectedIssue = _selectedIssue;
    if (selectedStatus == null || selectedIssue == null) return;

    final note = _internalNoteController.text.trim();
    if ((selectedStatus == IssueStatus.resolved ||
            selectedStatus == IssueStatus.rejected) &&
        note.isEmpty) {
      AppNotifications.showError(context, 'vendor_returns.note_required'.tr());
      return;
    }

    context.read<ReturnsCubit>().updateVendorIssueStatus(
      selectedIssue.orderId,
      selectedIssue.id,
      selectedStatus,
      note.isEmpty ? null : note,
    );
  }

  List<IssueStatus> _allowedNextStatuses(IssueStatus status) =>
      switch (status) {
        IssueStatus.submitted => [
          IssueStatus.underReview,
          IssueStatus.rejected,
        ],
        IssueStatus.underReview => [IssueStatus.resolved, IssueStatus.rejected],
        IssueStatus.resolved || IssueStatus.rejected => const [],
      };
}
