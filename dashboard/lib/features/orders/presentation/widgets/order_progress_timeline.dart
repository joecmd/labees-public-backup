import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:timelines_plus/timelines_plus.dart';

class OrderProgressTimeline extends StatelessWidget {
  const OrderProgressTimeline({super.key, required this.currentStatus});

  final OrderStatus currentStatus;

  @override
  Widget build(BuildContext context) {
    final states = _buildStates();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FixedTimeline.tileBuilder(
          theme: TimelineThemeData(nodePosition: 0),
          builder: TimelineTileBuilder.connected(
            itemCount: states.length,
            contentsAlign: ContentsAlign.basic,
            connectionDirection: ConnectionDirection.before,
            connectorBuilder: (context, index, type) {
              final state = states[index];
              return SolidLineConnector(
                color: state['isCompleted']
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
                  state['icon'] as IconData,
                  color: state['isCompleted']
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
                    context.tr(state['title'] as String),
                    style: state['isCompleted']
                        ? TextStyles.cairo16BlackBold
                        : TextStyles.cairo16OffWhiteRegular,
                  ),
                  Gap(48.h),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _buildStates() {
    // FR-015: `cancellationRequested` is never surfaced as the current status.
    // Treat it as its pre-request lifecycle position (pending) for the timeline.
    final effectiveStatus = currentStatus == OrderStatus.cancellationRequested
        ? OrderStatus.pending
        : currentStatus;

    // Cancelled orders show all steps as inactive
    if (effectiveStatus == OrderStatus.cancelled) {
      return [
        {
          'title': "Pending",
          'icon': CupertinoIcons.cube_box,
          'isCompleted': false,
        },
        {
          'title': "Preparing",
          'icon': Icons.local_shipping_outlined,
          'isCompleted': false,
        },
        {
          'title': "Out for Delivery",
          'icon': CupertinoIcons.cube_box,
          'isCompleted': false,
        },
        {'title': "Delivered", 'icon': Icons.check, 'isCompleted': false},
        {'title': "Cancelled", 'icon': Icons.cancel, 'isCompleted': true},
      ];
    }

    // Normal timeline for non-cancelled orders
    final timelineSteps = [
      OrderStatus.pending,
      OrderStatus.preparing,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];

    final currentIndex = timelineSteps.indexOf(effectiveStatus);

    return [
      {
        'title': "Pending",
        'icon': CupertinoIcons.cube_box,
        'isCompleted': currentIndex >= 0,
      },
      {
        'title': "Preparing",
        'icon': Icons.local_shipping_outlined,
        'isCompleted': currentIndex >= 1,
      },
      {
        'title': "Out for Delivery",
        'icon': CupertinoIcons.cube_box,
        'isCompleted': currentIndex >= 2,
      },
      {
        'title': "Delivered",
        'icon': Icons.check,
        'isCompleted': currentIndex >= 3,
      },
    ];
  }
}
