import 'package:flutter/material.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/features/admin/presentation/widgets/admin_sidebar.dart';

/// Shell layout for all /admin/* routes.
/// Renders [AdminSidebar] persistently alongside the routed [child] content.
/// The [Row] inherits [Directionality] from the locale so the sidebar
/// auto-flips to the right side in RTL.
class AdminDashboardShell extends StatelessWidget {
  final Widget child;
  final String activeRoute;

  const AdminDashboardShell({
    super.key,
    required this.child,
    required this.activeRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: Row(
        children: [
          AdminSidebar(activeRoute: activeRoute),
          Expanded(child: child),
        ],
      ),
    );
  }
}
