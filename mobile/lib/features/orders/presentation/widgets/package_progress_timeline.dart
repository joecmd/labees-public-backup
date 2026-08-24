import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/features/orders/data/models/order_timeline_entry_model.dart';
import 'package:timelines_plus/timelines_plus.dart';

class PackageProgressTimeline extends StatelessWidget {
  const PackageProgressTimeline({
    super.key,
    required this.currentStatus,
    this.timeline,
  });

  final OrderStatus currentStatus;

  /// Optional status history from the backend (status + timestamp). When
  /// present, each completed step shows when it happened and how long after the
  /// previous step. See READ-FIRST/00-PROJECT-VISION.md §3.
  final List<OrderTimelineEntryModel>? timeline;

  /// The ordered set of steps a normal (non-cancelled) order passes through.
  static const List<OrderStatus> _normalSteps = [
    OrderStatus.pending,
    OrderStatus.preparing,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final states = _buildStates();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.orders_packageProgress),
          style: TextStyles.cairo18DarkBlueBold,
        ),
        Gap(16.h),
        FixedTimeline.tileBuilder(
          theme: TimelineThemeData(nodePosition: 0),
          builder: TimelineTileBuilder.connected(
            itemCount: states.length,
            contentsAlign: ContentsAlign.basic,
            connectionDirection: ConnectionDirection.before,
            connectorBuilder: (context, index, type) {
              final state = states[index];
              return SolidLineConnector(
                color: state.isCompleted
                    ? AppColors.mainDarkBlueColor
                    : AppColors.offWhiteColor,
              );
            },
            indicatorBuilder: (context, index) {
              final state = states[index];
              return ContainerIndicator(
                size: 40.w,
                position: 0,
                child: Icon(
                  state.icon,
                  color: state.isCompleted
                      ? AppColors.mainDarkBlueColor
                      : AppColors.heavyOffWhiteColor,
                  size: 24.sp,
                ),
              );
            },
            contentsBuilder: (context, index) {
              final state = states[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    context.tr(state.titleKey),
                    style: state.isCompleted
                        ? TextStyles.cairo16BlackBold
                        : TextStyles.cairo16OffWhiteRegular,
                  ),
                  if (state.timestamp != null) ...[
                    Gap(2.h),
                    Text(
                      _formatTimestamp(state.timestamp!),
                      style: TextStyles.cairo15GreyRegular,
                    ),
                  ],
                  if (state.elapsedLabel != null) ...[
                    Gap(2.h),
                    Text(
                      state.elapsedLabel!,
                      style: TextStyles.cairo15GreyRegular,
                    ),
                  ],
                  Gap(48.h),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(DateTime ts) {
    return DateFormat('d MMM, h:mm a').format(ts.toLocal());
  }

  /// Human elapsed time between two timestamps, e.g. "in 4 min" / "in 2 h 10 min".
  String? _elapsedLabel(DateTime? from, DateTime? to) {
    if (from == null || to == null) return null;
    final diff = to.difference(from);
    if (diff.inSeconds <= 0) return null;
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    if (hours > 0) {
      return minutes > 0 ? '+ ${hours}h ${minutes}m' : '+ ${hours}h';
    }
    if (diff.inMinutes > 0) return '+ ${diff.inMinutes}m';
    return null;
  }

  DateTime? _timestampFor(OrderStatus status) {
    final entry = timeline?.firstWhere(
      (e) => e.status == status,
      orElse: () => OrderTimelineEntryModel(),
    );
    return entry?.timestamp;
  }

  List<_TimelineStepState> _buildStates() {
    // Cancelled orders: show the normal steps as inactive plus a Cancelled step.
    if (currentStatus == OrderStatus.cancelled) {
      return [
        _TimelineStepState(
          titleKey: LocaleKeys.orders_status_pending,
          icon: CupertinoIcons.cube_box,
          isCompleted: false,
        ),
        _TimelineStepState(
          titleKey: LocaleKeys.orders_status_preparing,
          icon: Icons.local_shipping_outlined,
          isCompleted: false,
        ),
        _TimelineStepState(
          titleKey: LocaleKeys.orders_status_outForDelivery,
          icon: CupertinoIcons.cube_box,
          isCompleted: false,
        ),
        _TimelineStepState(
          titleKey: LocaleKeys.orders_status_delivered,
          icon: Icons.check,
          isCompleted: false,
        ),
        _TimelineStepState(
          titleKey: LocaleKeys.orders_status_cancelled,
          icon: Icons.cancel,
          isCompleted: true,
          timestamp: _timestampFor(OrderStatus.cancelled),
        ),
      ];
    }

    // A cancellation request in flight maps onto the "preparing" position for
    // progress purposes (it can only happen after the order is accepted).
    final effectiveStatus = currentStatus == OrderStatus.cancellationRequested
        ? OrderStatus.preparing
        : currentStatus;
    final currentIndex = _normalSteps.indexOf(effectiveStatus);

    final icons = <IconData>[
      CupertinoIcons.cube_box,
      Icons.local_shipping_outlined,
      CupertinoIcons.cube_box,
      Icons.check,
    ];
    final titleKeys = <String>[
      LocaleKeys.orders_status_pending,
      LocaleKeys.orders_status_preparing,
      LocaleKeys.orders_status_outForDelivery,
      LocaleKeys.orders_status_delivered,
    ];

    DateTime? previousTimestamp;
    return List.generate(_normalSteps.length, (index) {
      final timestamp = _timestampFor(_normalSteps[index]);
      final elapsed = _elapsedLabel(previousTimestamp, timestamp);
      if (timestamp != null) previousTimestamp = timestamp;
      return _TimelineStepState(
        titleKey: titleKeys[index],
        icon: icons[index],
        isCompleted: currentIndex >= index,
        timestamp: timestamp,
        elapsedLabel: elapsed,
      );
    });
  }
}

class _TimelineStepState {
  const _TimelineStepState({
    required this.titleKey,
    required this.icon,
    required this.isCompleted,
    this.timestamp,
    this.elapsedLabel,
  });

  final String titleKey;
  final IconData icon;
  final bool isCompleted;
  final DateTime? timestamp;
  final String? elapsedLabel;
}
