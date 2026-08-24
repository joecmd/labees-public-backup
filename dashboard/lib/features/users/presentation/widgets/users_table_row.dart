import 'package:flutter/material.dart';

/// Data model for a user row in the users management table.
class UserRowData {
  final String initials;
  final Color initialsColor;
  final Color initialsBgColor;
  final String name;
  final String? subtitle;
  final String userType;
  final Color userTypeBgColor;
  final Color userTypeTextColor;
  final String email;
  final String phone;
  final String joinDate;
  final String activity;
  final String status;
  final Color statusBgColor;
  final Color statusTextColor;

  const UserRowData({
    required this.initials,
    required this.initialsColor,
    required this.initialsBgColor,
    required this.name,
    this.subtitle,
    required this.userType,
    required this.userTypeBgColor,
    required this.userTypeTextColor,
    required this.email,
    required this.phone,
    required this.joinDate,
    required this.activity,
    required this.status,
    required this.statusBgColor,
    required this.statusTextColor,
  });
}

// /// The users table header row.
// class UsersTableHeader extends StatelessWidget {
//   const UsersTableHeader({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: AppColors.whiteColor,
//       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//       child: Row(
//         children: [
//           SizedBox(width: 39.w + 12.w), // avatar placeholder
//           _headerCell('NAME', flex: 3),
//           _headerCell('USER TYPE', flex: 2),
//           _headerCell('EMAIL/PHONE', flex: 3),
//           _headerCell('JOIN DATE', flex: 2),
//           _headerCell('TOTAL\nACTIVITY/SPEND', flex: 2),
//           _headerCell('STATUS', flex: 2),
//         ],
//       ),
//     );
//   }

//   Widget _headerCell(String label, {required int flex}) {
//     return Expanded(
//       flex: flex,
//       child: Text(
//         label,
//         style: TextStyle(
//           fontFamily: FontFamilyHelper.cairo,
//           fontSize: 13.sp,
//           fontWeight: FontWeightHelper.bold,
//           color: AppColors.mainDarkBlueColor,
//         ),
//       ),
//     );
//   }
// }

// /// A single data row in the users management table.
// class UserTableRow extends StatelessWidget {
//   final UserRowData data;
//   final bool isHighlighted;

//   const UserTableRow({
//     super.key,
//     required this.data,
//     this.isHighlighted = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: isHighlighted
//           ? AppColors.whiteColor.withValues(alpha: 0.5)
//           : Colors.white,
//       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           // Avatar
//           Container(
//             width: 39.w,
//             height: 39.h,
//             decoration: BoxDecoration(
//               color: data.initialsBgColor,
//               shape: BoxShape.circle,
//             ),
//             alignment: Alignment.center,
//             child: Text(
//               data.initials,
//               style: TextStyle(
//                 fontFamily: FontFamilyHelper.cairo,
//                 fontSize: 13.sp,
//                 fontWeight: FontWeightHelper.bold,
//                 color: data.initialsColor,
//               ),
//             ),
//           ),
//           SizedBox(width: 12.w),

//           // Name + subtitle
//           Expanded(
//             flex: 3,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   data.name,
//                   style: TextStyle(
//                     fontFamily: FontFamilyHelper.cairo,
//                     fontSize: 14.sp,
//                     fontWeight: FontWeightHelper.bold,
//                     color: AppColors.mainDarkBlueColor,
//                   ),
//                 ),
//                 if (data.subtitle != null)
//                   Text(
//                     data.subtitle!,
//                     style: TextStyle(
//                       fontFamily: FontFamilyHelper.cairo,
//                       fontSize: 13.sp,
//                       fontWeight: FontWeightHelper.medium,
//                       color: AppColors.greyBlueColor,
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           // User type badge
//           Expanded(
//             flex: 2,
//             child: _UserTypeBadge(
//               label: data.userType,
//               bgColor: data.userTypeBgColor,
//               textColor: data.userTypeTextColor,
//             ),
//           ),

//           // Email / phone
//           Expanded(
//             flex: 3,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   data.email,
//                   style: TextStyle(
//                     fontFamily: FontFamilyHelper.cairo,
//                     fontSize: 11.sp,
//                     fontWeight: FontWeightHelper.bold,
//                     color: AppColors.mainDarkBlueColor,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 Text(
//                   data.phone,
//                   style: TextStyle(
//                     fontFamily: FontFamilyHelper.cairo,
//                     fontSize: 11.sp,
//                     fontWeight: FontWeightHelper.bold,
//                     color: AppColors.greyBlueColor,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Join date
//           Expanded(
//             flex: 2,
//             child: Text(
//               data.joinDate,
//               style: TextStyle(
//                 fontFamily: FontFamilyHelper.cairo,
//                 fontSize: 11.sp,
//                 fontWeight: FontWeightHelper.bold,
//                 color: AppColors.mainDarkBlueColor,
//               ),
//             ),
//           ),

//           // Activity / spend
//           Expanded(
//             flex: 2,
//             child: Text(
//               data.activity,
//               style: TextStyle(
//                 fontFamily: FontFamilyHelper.cairo,
//                 fontSize: 11.sp,
//                 fontWeight: FontWeightHelper.bold,
//                 color: AppColors.mainDarkBlueColor,
//               ),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),

//           // Status badge
//           Expanded(
//             flex: 2,
//             child: _StatusBadge(
//               label: data.status,
//               bgColor: data.statusBgColor,
//               textColor: data.statusTextColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _UserTypeBadge extends StatelessWidget {
//   final String label;
//   final Color bgColor;
//   final Color textColor;

//   const _UserTypeBadge({
//     required this.label,
//     required this.bgColor,
//     required this.textColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 21.h,
//       constraints: BoxConstraints(maxWidth: 80.w),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(10.5.r),
//       ),
//       alignment: Alignment.center,
//       padding: EdgeInsets.symmetric(horizontal: 8.w),
//       child: Text(
//         label,
//         style: TextStyle(
//           fontFamily: FontFamilyHelper.cairo,
//           fontSize: 11.sp,
//           fontWeight: FontWeightHelper.bold,
//           color: textColor,
//         ),
//         overflow: TextOverflow.ellipsis,
//       ),
//     );
//   }
// }

// class _StatusBadge extends StatelessWidget {
//   final String label;
//   final Color bgColor;
//   final Color textColor;

//   const _StatusBadge({
//     required this.label,
//     required this.bgColor,
//     required this.textColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 21.h,
//       constraints: BoxConstraints(maxWidth: 80.w),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(10.5.r),
//       ),
//       alignment: Alignment.center,
//       padding: EdgeInsets.symmetric(horizontal: 8.w),
//       child: Text(
//         label,
//         style: TextStyle(
//           fontFamily: FontFamilyHelper.cairo,
//           fontSize: 11.sp,
//           fontWeight: FontWeightHelper.bold,
//           color: textColor,
//         ),
//         overflow: TextOverflow.ellipsis,
//       ),
//     );
//   }
// }
