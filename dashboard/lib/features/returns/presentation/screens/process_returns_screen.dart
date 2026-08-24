import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/localization/locale_keys.g.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_list_item_model.dart';
import 'package:labees_dashboard/features/returns/data/models/update_issue_status_request_model.dart';
import 'package:labees_dashboard/features/returns/presentation/cubits/returns_cubit.dart';
import 'package:labees_dashboard/features/returns/presentation/cubits/returns_state.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_card.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_detail_card.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_filter_row.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_search_bar.dart';
import 'package:labees_dashboard/features/returns/presentation/widgets/return_status_badge.dart';

/// Process Returns screen — admin shell only.
/// Vendor returns are handled by [VendorReturnsScreen].
class ProcessReturnsScreen extends StatefulWidget {
  const ProcessReturnsScreen({super.key});

  static const String routePath = '/admin/returns';

  @override
  State<ProcessReturnsScreen> createState() => _ProcessReturnsScreenState();
}

class _ProcessReturnsScreenState extends State<ProcessReturnsScreen> {
  IssueListItemModel? _selectedIssue;
  IssueStatus? _filterStatus;
  IssueType? _filterType;
  String? _activeSearch;

  final TextEditingController _adminNoteController = TextEditingController();
  IssueStatus? _selectedUpdateStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReturnsCubit>().fetchIssues();
    });
  }

  @override
  void dispose() {
    _adminNoteController.dispose();
    super.dispose();
  }

  void _onIssueSelected(IssueListItemModel issue) {
    setState(() {
      _selectedIssue = issue;
      _adminNoteController.clear();
      _selectedUpdateStatus = null;
    });
    context.read<ReturnsCubit>().fetchIssueDetail(issue.orderId, issue.id);
  }

  void _onSearchChanged(String query) {
    _activeSearch = query.isEmpty ? null : query;
    context.read<ReturnsCubit>().fetchIssues(
      search: _activeSearch,
      status: _filterStatus,
      type: _filterType,
    );
  }

  void _onStatusFilterChanged(IssueStatus? status) {
    setState(() => _filterStatus = status);
    context.read<ReturnsCubit>().fetchIssues(
      search: _activeSearch,
      status: status,
      type: _filterType,
    );
  }

  void _onTypeFilterChanged(IssueType? type) {
    setState(() => _filterType = type);
    context.read<ReturnsCubit>().fetchIssues(
      search: _activeSearch,
      status: _filterStatus,
      type: type,
    );
  }

  void _onSubmitStatusUpdate() {
    if (_selectedUpdateStatus == null || _selectedIssue == null) return;
    final note = _adminNoteController.text.trim();
    if ((_selectedUpdateStatus == IssueStatus.resolved ||
            _selectedUpdateStatus == IssueStatus.rejected) &&
        note.isEmpty) {
      AppNotifications.showError(context, 'returns.note_required'.tr());
      return;
    }
    context.read<ReturnsCubit>().updateIssueStatus(
      _selectedIssue!.orderId,
      _selectedIssue!.id,
      UpdateIssueStatusRequestModel(
        status: _selectedUpdateStatus!,
        adminNote: note.isEmpty ? null : note,
      ),
    );
  }

  String _formatDate(DateTime dt) => DateFormat('MMM d, y').format(dt);

  @override
  Widget build(BuildContext context) => _buildAdminView();

  // ── Admin live view ──────────────────────────────────────────────────────────
  Widget _buildAdminView() {
    return BlocListener<ReturnsCubit, ReturnsState>(
      listenWhen: (_, curr) => curr.maybeWhen(
        updateSuccess: (_) => true,
        updateError: (_) => true,
        orElse: () => false,
      ),
      listener: (context, state) {
        state.whenOrNull(
          updateSuccess: (issue) {
            AppNotifications.showSuccess(
              context,
              'returns.update_success'.tr(),
            );
            if (_selectedIssue != null) {
              context.read<ReturnsCubit>().fetchIssueDetail(
                _selectedIssue!.orderId,
                _selectedIssue!.id,
              );
              context.read<ReturnsCubit>().fetchIssues(
                search: _activeSearch,
                status: _filterStatus,
                type: _filterType,
              );
            }
            setState(() {
              _adminNoteController.clear();
              _selectedUpdateStatus = null;
            });
          },
          updateError: (message) =>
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
    return PagedListView<int, IssueListItemModel>(
      pagingController: cubit.pagingController,
      builderDelegate: PagedChildBuilderDelegate<IssueListItemModel>(
        noItemsFoundIndicatorBuilder: (_) => Center(
          child: Text(
            LocaleKeys.returns_noIssuesFound.tr(),
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 14.sp,
              color: AppColors.greyBlueColor,
            ),
          ),
        ),
        firstPageErrorIndicatorBuilder: (_) => ErrorRetryWidget(
          message:
              cubit.pagingController.error?.toString() ??
              LocaleKeys.returns_noIssuesFound.tr(),
          onRetry: () => cubit.fetchIssues(
            search: _activeSearch,
            status: _filterStatus,
            type: _filterType,
          ),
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
        detailLoading: () => true,
        detailSuccess: (_) => true,
        detailError: (_) => true,
        updateLoading: () => true,
        orElse: () => false,
      ),
      builder: (context, state) {
        if (_selectedIssue == null) {
          return Center(
            child: Text(
              'returns.select_issue'.tr(),
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 14.sp,
                color: AppColors.greyBlueColor,
              ),
            ),
          );
        }

        return state.maybeWhen(
          detailLoading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          detailError: (message) => ErrorRetryWidget(
            message: message,
            onRetry: () => context.read<ReturnsCubit>().fetchIssueDetail(
              _selectedIssue!.orderId,
              _selectedIssue!.id,
            ),
          ),
          detailSuccess: (issue) => SingleChildScrollView(
            child: Column(
              children: [
                ReturnDetailCard(
                  issue: issue,
                  customerName: _selectedIssue!.customer.fullName,
                ),
                _buildAdminUpdateSection(issue.status),
              ],
            ),
          ),
          updateLoading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          orElse: () => const ReturnDetailCard(),
        );
      },
    );
  }

  Widget _buildAdminUpdateSection(IssueStatus currentStatus) {
    final isTerminal =
        currentStatus == IssueStatus.resolved ||
        currentStatus == IssueStatus.rejected;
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
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 16.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              const Spacer(),
              ReturnStatusBadge(status: currentStatus),
            ],
          ),
          Gap(12.h),
          DropdownButtonFormField<IssueStatus>(
            initialValue: _selectedUpdateStatus,
            decoration: InputDecoration(
              labelText: 'returns.move_issue_to'.tr(),
            ),
            items: _allowedNextStatuses(currentStatus)
                .map(
                  (status) => DropdownMenuItem(
                    value: status,
                    child: Text(status.label),
                  ),
                )
                .toList(),
            onChanged: isTerminal
                ? null
                : (value) => setState(() => _selectedUpdateStatus = value),
          ),
          Gap(12.h),
          AppTextFormField(
            controller: _adminNoteController,
            hintText: 'returns.internal_note'.tr(),
            validator: (_) => null,
            maxLines: 3,
          ),
          Gap(14.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SizedBox(
              width: 160.w,
              child: AppTextButton(
                text: 'returns.update_issue'.tr(),
                onPressed: !isTerminal && _selectedUpdateStatus != null
                    ? _onSubmitStatusUpdate
                    : null,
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
