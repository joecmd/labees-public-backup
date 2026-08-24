import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';
import 'package:labees_dashboard/features/admin/data/models/admin_dashboard_stats_model.dart';

/// Admin dashboard: per-vendor commission breakdown over delivered orders.
/// Columns: Vendor | Plan | Orders | Gross | Platform Profit | Payout Owed.
class VendorCommissionTable extends StatelessWidget {
  const VendorCommissionTable({super.key, required this.rows});

  final List<VendorCommissionRowModel> rows;

  String _qar(double v) => 'QAR ${v.toStringAsFixed(0)}';
  String _pct(double rate) => '${(rate * 100).toStringAsFixed(0)}%';

  @override
  Widget build(BuildContext context) {
    return AppTable<VendorCommissionRowModel>(
      shrinkWrap: true,
      items: rows,
      columns: [
        AppTableColumn(
          label: 'VENDOR',
          flex: 3,
          cellBuilder: (r) => Text(
            r.brandName,
            style: TextStyles.cairo14DarkBlueMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        AppTableColumn(
          label: 'PLAN',
          fixedWidth: 80.w,
          cellBuilder: (r) =>
              Text(_pct(r.commissionRate), style: TextStyles.cairo14DarkBlueMedium),
        ),
        AppTableColumn(
          label: 'ORDERS',
          fixedWidth: 80.w,
          cellBuilder: (r) =>
              Text('${r.orders}', style: TextStyles.cairo14DarkBlueMedium),
        ),
        AppTableColumn(
          label: 'GROSS',
          flex: 2,
          cellBuilder: (r) =>
              Text(_qar(r.gross), style: TextStyles.cairo14DarkBlueMedium),
        ),
        AppTableColumn(
          label: 'PLATFORM PROFIT',
          flex: 2,
          cellBuilder: (r) => Text(
            _qar(r.platformProfit),
            style: TextStyles.cairo14DarkBlueMedium,
          ),
        ),
        AppTableColumn(
          label: 'PAYOUT OWED',
          flex: 2,
          cellBuilder: (r) =>
              Text(_qar(r.payoutOwed), style: TextStyles.cairo14DarkBlueMedium),
        ),
      ],
    );
  }
}
