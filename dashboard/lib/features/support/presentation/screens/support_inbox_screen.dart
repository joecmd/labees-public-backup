import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/support/data/models/support_ticket_model.dart';
import 'package:labees_dashboard/features/support/presentation/cubits/support_cubit.dart';
import 'package:labees_dashboard/features/support/presentation/cubits/support_state.dart';
import 'package:labees_dashboard/features/users/data/models/admin_user_model.dart';

class SupportInboxScreen extends StatelessWidget {
  static const routePath = '/admin/support';
  const SupportInboxScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GetIt.instance<SupportCubit>()..load(),
    child: const _SupportInboxView(),
  );
}

class _SupportInboxView extends StatefulWidget {
  const _SupportInboxView();

  @override
  State<_SupportInboxView> createState() => _SupportInboxViewState();
}

class _SupportInboxViewState extends State<_SupportInboxView> {
  final _replyController = TextEditingController();
  final _resolutionNotesController = TextEditingController();
  String? _status;
  String? _priority;
  bool _overdue = false;
  bool _unassigned = false;

  @override
  void dispose() {
    _replyController.dispose();
    _resolutionNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SupportCubit, SupportState>(
      listenWhen: (_, current) => current is SupportActionError,
      listener: (context, state) => state.whenOrNull(
        actionError: (message) => AppNotifications.showError(context, message),
      ),
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Support Inbox', style: TextStyles.cairo22DarkBlueBold),
              Gap(4.h),
              Text(
                'Review SLA risk, ownership, and customer conversations.',
                style: TextStyles.cairo14greyBlueRegular,
              ),
              Gap(18.h),
              _filters(),
              Gap(14.h),
              Expanded(child: _content()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filters() {
    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 180.w,
          child: DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: null, child: Text('All statuses')),
              DropdownMenuItem(value: 'open', child: Text('Open')),
              DropdownMenuItem(
                value: 'in_progress',
                child: Text('In progress'),
              ),
              DropdownMenuItem(
                value: 'pending_customer',
                child: Text('Pending customer'),
              ),
              DropdownMenuItem(value: 'resolved', child: Text('Resolved')),
              DropdownMenuItem(value: 'closed', child: Text('Closed')),
              DropdownMenuItem(value: 'escalated', child: Text('Escalated')),
              DropdownMenuItem(value: 'reopened', child: Text('Reopened')),
            ],
            onChanged: (value) {
              setState(() => _status = value);
              _applyFilters();
            },
          ),
        ),
        SizedBox(
          width: 170.w,
          child: DropdownButtonFormField<String>(
            initialValue: _priority,
            decoration: const InputDecoration(labelText: 'Priority'),
            items: const [
              DropdownMenuItem(value: null, child: Text('All priorities')),
              DropdownMenuItem(value: 'low', child: Text('Low')),
              DropdownMenuItem(value: 'medium', child: Text('Medium')),
              DropdownMenuItem(value: 'high', child: Text('High')),
              DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
              DropdownMenuItem(value: 'critical', child: Text('Critical')),
            ],
            onChanged: (value) {
              setState(() => _priority = value);
              _applyFilters();
            },
          ),
        ),
        FilterChip(
          label: const Text('Overdue'),
          selected: _overdue,
          onSelected: (value) {
            setState(() => _overdue = value);
            _applyFilters();
          },
        ),
        FilterChip(
          label: const Text('Unassigned'),
          selected: _unassigned,
          onSelected: (value) {
            setState(() => _unassigned = value);
            _applyFilters();
          },
        ),
      ],
    );
  }

  void _applyFilters() => context.read<SupportCubit>().applyFilters(
    nextStatus: _status,
    nextPriority: _priority,
    nextOverdue: _overdue,
    nextUnassigned: _unassigned,
  );

  Widget _content() => BlocBuilder<SupportCubit, SupportState>(
    builder: (context, state) => state.maybeWhen(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (message) => ErrorRetryWidget(
        message: message,
        onRetry: context.read<SupportCubit>().load,
      ),
      ready: (tickets, selected, agents, actionLoading) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 340.w,
            child: tickets.isEmpty
                ? Center(
                    child: Text(
                      'No tickets match these filters.',
                      style: TextStyles.cairo14greyBlueRegular,
                    ),
                  )
                : ListView.separated(
                    itemCount: tickets.length,
                    separatorBuilder: (_, _) => Gap(8.h),
                    itemBuilder: (_, index) => _ticketTile(
                      tickets[index],
                      selected?.id == tickets[index].id,
                    ),
                  ),
          ),
          Gap(18.w),
          Expanded(
            child: selected == null
                ? _emptyDetail()
                : _ticketDetail(selected, agents, actionLoading),
          ),
        ],
      ),
      orElse: () => const SizedBox.shrink(),
    ),
  );

  Widget _ticketTile(SupportTicketModel ticket, bool selected) => InkWell(
    onTap: () => context.read<SupportCubit>().select(ticket.id),
    borderRadius: BorderRadius.circular(8.r),
    child: Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: selected ? AppColors.offWhiteColor : AppColors.whiteColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: selected
              ? AppColors.mainDarkBlueColor
              : AppColors.greyBlueColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.cairo14DarkBlueMedium,
                ),
              ),
              if (ticket.isOverdue)
                Icon(
                  Icons.timer_off_outlined,
                  size: 18.sp,
                  color: AppColors.redColor,
                ),
            ],
          ),
          Gap(4.h),
          Text(
            '#${ticket.ticketNumber} • ${ticket.customer.fullName ?? ticket.customer.email ?? 'Customer'}',
            style: TextStyles.cairo12DarkBlueRegular,
          ),
          Gap(8.h),
          Row(
            children: [
              _tag(ticket.status.replaceAll('_', ' ')),
              Gap(6.w),
              _tag(ticket.priority),
              const Spacer(),
              Text(
                DateFormat('MMM d').format(ticket.createdAt),
                style: TextStyles.cairo12DarkBlueRegular,
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _emptyDetail() => Container(
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.greyBlueColor.withValues(alpha: 0.2)),
      borderRadius: BorderRadius.circular(8.r),
    ),
    child: Text(
      'Select a ticket to review the conversation.',
      style: TextStyles.cairo14greyBlueRegular,
    ),
  );

  Widget _ticketDetail(
    SupportTicketModel ticket,
    List<AdminUserModel> agents,
    bool actionLoading,
  ) {
    final isClosed = ticket.status == 'resolved' || ticket.status == 'closed';
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.2),
        ),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ticket.subject, style: TextStyles.cairo22DarkBlueBold),
                    Text(
                      '#${ticket.ticketNumber} • ${ticket.type.replaceAll('_', ' ')}',
                      style: TextStyles.cairo14greyBlueRegular,
                    ),
                  ],
                ),
              ),
              if (actionLoading)
                const CircularProgressIndicator(strokeWidth: 2),
            ],
          ),
          Gap(16.h),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey('agent-${ticket.assignedAgent?.id}'),
                  initialValue: ticket.assignedAgent?.id,
                  decoration: const InputDecoration(labelText: 'Assigned to'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Unassigned'),
                    ),
                    ...agents.map(
                      (agent) => DropdownMenuItem<String>(
                        value: agent.id,
                        child: Text(agent.fullName),
                      ),
                    ),
                  ],
                  onChanged: actionLoading
                      ? null
                      : (value) => context.read<SupportCubit>().assign(
                          ticket.id,
                          value,
                        ),
                ),
              ),
              Gap(10.w),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey('priority-${ticket.priority}'),
                  initialValue: ticket.priority,
                  decoration: const InputDecoration(labelText: 'Priority'),
                  items: const ['low', 'medium', 'high', 'urgent', 'critical']
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: actionLoading
                      ? null
                      : (value) => context.read<SupportCubit>().setPriority(
                          ticket.id,
                          value!,
                        ),
                ),
              ),
              Gap(10.w),
              Expanded(child: _statusControl(ticket, actionLoading)),
            ],
          ),
          Gap(16.h),
          Text(
            ticket.description ?? '',
            style: TextStyles.cairo14DarkBlueRegular,
          ),
          Gap(14.h),
          Expanded(
            child: ListView.separated(
              itemCount: ticket.messages.length,
              separatorBuilder: (_, _) => Gap(8.h),
              itemBuilder: (_, index) => _message(ticket.messages[index]),
            ),
          ),
          if (!isClosed) ...[
            Gap(12.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AppTextFormField(
                    controller: _replyController,
                    hintText: 'Reply to the customer',
                    validator: (_) => null,
                    maxLines: 3,
                  ),
                ),
                Gap(10.w),
                SizedBox(
                  width: 110.w,
                  child: AppTextButton(
                    text: 'Send',
                    onPressed: actionLoading
                        ? null
                        : () {
                            final message = _replyController.text.trim();
                            if (message.isEmpty) return;
                            context.read<SupportCubit>().reply(
                              ticket.id,
                              message,
                            );
                            _replyController.clear();
                          },
                    textStyle: TextStyles.cairo14WhiteBold,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusControl(SupportTicketModel ticket, bool loading) =>
      DropdownButtonFormField<String>(
        key: ValueKey('status-${ticket.status}'),
        initialValue: ticket.status,
        decoration: const InputDecoration(labelText: 'Status'),
        items:
            const [
                  'open',
                  'in_progress',
                  'pending_customer',
                  'resolved',
                  'closed',
                  'reopened',
                ]
                .map(
                  (value) => DropdownMenuItem(
                    value: value,
                    child: Text(value.replaceAll('_', ' ')),
                  ),
                )
                .toList(),
        onChanged: loading
            ? null
            : (value) async {
                if (value == null || value == ticket.status) return;
                if (value == 'resolved' || value == 'closed') {
                  await _resolveTicket(ticket, value);
                } else {
                  if (mounted) {
                    context.read<SupportCubit>().setStatus(ticket.id, value);
                  }
                }
              },
      );

  Future<void> _resolveTicket(SupportTicketModel ticket, String status) async {
    String resolution = 'resolved_successfully';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Resolve ticket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: resolution,
              decoration: const InputDecoration(labelText: 'Resolution'),
              items:
                  const [
                        'resolved_successfully',
                        'refund_issued',
                        'replacement_sent',
                        'customer_educated',
                        'policy_clarified',
                        'technical_fix_applied',
                        'no_action_required',
                        'duplicate_issue',
                        'invalid_complaint',
                      ]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(value.replaceAll('_', ' ')),
                        ),
                      )
                      .toList(),
              onChanged: (value) => resolution = value!,
            ),
            Gap(12.h),
            AppTextFormField(
              controller: _resolutionNotesController,
              hintText: 'Resolution notes',
              validator: (_) => null,
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<SupportCubit>().setStatus(
        ticket.id,
        status,
        resolution: resolution,
        notes: _resolutionNotesController.text.trim(),
      );
      _resolutionNotesController.clear();
    }
  }

  Widget _message(SupportMessageModel message) {
    final fromAgent = message.sender.type == 'agent';
    return Align(
      alignment: fromAgent
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(maxWidth: 520.w),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: fromAgent
              ? AppColors.mainDarkBlueColor
              : AppColors.offWhiteColor,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.message,
              style: fromAgent
                  ? TextStyles.cairo14WhiteBold
                  : TextStyles.cairo14DarkBlueRegular,
            ),
            Text(
              DateFormat('MMM d, HH:mm').format(message.timestamp),
              style: TextStyles.cairo12DarkBlueRegular.copyWith(
                color: fromAgent ? Colors.white70 : AppColors.greyBlueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text) => Container(
    padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
    decoration: BoxDecoration(
      color: AppColors.offWhiteColor,
      borderRadius: BorderRadius.circular(4.r),
    ),
    child: Text(text, style: TextStyles.cairo12DarkBlueRegular),
  );
}
