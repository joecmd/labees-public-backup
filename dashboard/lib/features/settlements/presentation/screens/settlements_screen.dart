import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/settlements/data/models/settlement_model.dart';
import 'package:labees_dashboard/features/settlements/presentation/cubits/settlements_cubit.dart';
import 'package:labees_dashboard/features/settlements/presentation/cubits/settlements_state.dart';

class SettlementsScreen extends StatelessWidget {
  static const routePath = '/admin/settlements';
  const SettlementsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GetIt.instance<SettlementsCubit>()..load(),
    child: const _SettlementsView(),
  );
}

class _SettlementsView extends StatefulWidget {
  const _SettlementsView();

  @override
  State<_SettlementsView> createState() => _SettlementsViewState();
}

class _SettlementsViewState extends State<_SettlementsView> {
  SettlementStatus? _status;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettlementsCubit, SettlementsState>(
      listenWhen: (_, current) =>
          current is SettlementsActionError ||
          current is SettlementsActionSuccess,
      listener: (context, state) {
        state.whenOrNull(
          actionError: (message) =>
              AppNotifications.showError(context, message),
          actionSuccess: (message) =>
              AppNotifications.showSuccess(context, message),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'settlements.title'.tr(),
                style: TextStyles.cairo22DarkBlueBold,
              ),
              Gap(4.h),
              Text(
                'settlements.subtitle'.tr(),
                style: TextStyles.cairo14greyBlueRegular,
              ),
              Gap(16.h),
              _toolbar(),
              Gap(14.h),
              Expanded(child: _content()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolbar() {
    final cubit = context.read<SettlementsCubit>();
    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text(DateFormat('MMMM yyyy').format(DateTime.parse('${cubit.month}-01'))),
          onPressed: _selectMonth,
        ),
        SegmentedButton<SettlementStatus?>(
          segments: [
            ButtonSegment(value: null, label: Text('settlements.all'.tr())),
            ButtonSegment(
              value: SettlementStatus.pending,
              label: Text('settlements.pending'.tr()),
            ),
            ButtonSegment(
              value: SettlementStatus.paid,
              label: Text('settlements.paid'.tr()),
            ),
          ],
          selected: {_status},
          onSelectionChanged: (value) => setState(() => _status = value.first),
        ),
      ],
    );
  }

  Future<void> _selectMonth() async {
    final cubit = context.read<SettlementsCubit>();
    final current = DateTime.parse('${cubit.month}-01');
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (date == null || !mounted) return;
    await cubit.load(
      selectedMonth: '${date.year}-${date.month.toString().padLeft(2, '0')}',
    );
  }

  Widget _content() => BlocBuilder<SettlementsCubit, SettlementsState>(
    builder: (context, state) => state.maybeWhen(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (message) => ErrorRetryWidget(
        message: message,
        onRetry: context.read<SettlementsCubit>().load,
      ),
      ready: (data, selected, actionLoading) {
        final rows = data.settlements
            .where((row) => _status == null || row.status == _status)
            .toList();
        final visibleSelected = rows.any(
          (row) => row.brandId == selected?.brandId,
        )
            ? selected
            : null;
        return Column(
          children: [
            _summary(data.totals),
            Gap(14.h),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 850) {
                    return ListView(
                      children: [
                        _list(rows, visibleSelected),
                        Gap(14.h),
                        if (visibleSelected != null)
                          _detail(visibleSelected, actionLoading),
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 370.w,
                        child: _list(rows, visibleSelected),
                      ),
                      Gap(16.w),
                      Expanded(
                        child: visibleSelected == null
                            ? _emptyDetail()
                            : SingleChildScrollView(
                                child: _detail(visibleSelected, actionLoading),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
      orElse: () => const SizedBox.shrink(),
    ),
  );

  Widget _summary(SettlementTotalsModel totals) => Wrap(
    spacing: 10.w,
    runSpacing: 10.h,
    children: [
      _metric('settlements.gross_sales'.tr(), totals.grossSales),
      _metric('settlements.labees_commission'.tr(), totals.commissionAmount),
      _metric('settlements.refunds'.tr(), totals.refundDeduction),
      _metric('settlements.amount_owed'.tr(), totals.amountDue, emphasized: true),
    ],
  );

  Widget _metric(String label, double value, {bool emphasized = false}) =>
      Container(
        width: 220.w,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: emphasized ? AppColors.mainDarkBlueColor : AppColors.offWhiteColor,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: emphasized
                  ? TextStyles.cairo14WhiteMedium
                  : TextStyles.cairo12DarkBlueRegular,
            ),
            Text(
              _qar(value),
              style: emphasized
                  ? TextStyles.cairo16WhiteBold
                  : TextStyles.cairo18DarkBlueBold,
            ),
          ],
        ),
      );

  Widget _list(List<SettlementRowModel> rows, SettlementRowModel? selected) {
    if (rows.isEmpty) {
      return Center(
        child: Text(
          'settlements.no_results'.tr(),
          style: TextStyles.cairo14greyBlueRegular,
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      itemCount: rows.length,
      separatorBuilder: (_, _) => Gap(8.h),
      itemBuilder: (_, index) {
        final row = rows[index];
        final active = row.brandId == selected?.brandId;
        return InkWell(
          onTap: () => context.read<SettlementsCubit>().select(row),
          borderRadius: BorderRadius.circular(8.r),
          child: Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: active ? AppColors.offWhiteColor : Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: active
                    ? AppColors.mainDarkBlueColor
                    : AppColors.greyBlueColor.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(row.brandName, style: TextStyles.cairo14DarkBlueMedium),
                      Gap(2.h),
                      Text(
                        '${row.orderCount} ${'settlements.orders'.tr()} · ${_percent(row.commissionRate)}',
                        style: TextStyles.cairo12DarkBlueRegular,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_qar(row.amountDue), style: TextStyles.cairo14DarkBlueBold),
                    _statusBadge(row),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statusBadge(SettlementRowModel row) => Container(
    margin: EdgeInsets.only(top: 4.h),
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
    decoration: BoxDecoration(
      color: row.status == SettlementStatus.paid
          ? AppColors.approvedBadgeBg
          : AppColors.offWhiteColor,
      borderRadius: BorderRadius.circular(8.r),
    ),
    child: Text(
      row.status == SettlementStatus.paid
          ? 'settlements.paid'.tr()
          : 'settlements.pending'.tr(),
      style: TextStyles.cairo12DarkBlueRegular,
    ),
  );

  Widget _emptyDetail() => Center(
    child: Text(
      'settlements.select_brand'.tr(),
      style: TextStyles.cairo14greyBlueRegular,
    ),
  );

  Widget _detail(SettlementRowModel row, bool actionLoading) => Container(
    padding: EdgeInsets.all(18.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8.r),
      border: Border.all(color: AppColors.greyBlueColor.withValues(alpha: 0.25)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(row.brandName, style: TextStyles.cairo20DarkBlueBold)),
            _statusBadge(row),
          ],
        ),
        Gap(14.h),
        _breakdown(row),
        Gap(18.h),
        _sectionHeader('settlements.bank_details'.tr(), Icons.account_balance_outlined),
        Gap(8.h),
        _bankSummary(row),
        Gap(8.h),
        AppTextButton(
          text: 'settlements.edit_bank'.tr(),
          prefixIcon: const Icon(Icons.edit_outlined, color: Colors.white),
          buttonMinSize: const Size(0, 42),
          onPressed: actionLoading ? null : () => _showBankDialog(row),
        ),
        Gap(18.h),
        _sectionHeader('settlements.commission'.tr(), Icons.percent_outlined),
        Gap(8.h),
        DropdownButtonFormField<CommissionPlan>(
          initialValue: row.commissionPlan,
          decoration: InputDecoration(labelText: 'settlements.commission_plan'.tr()),
          items: CommissionPlan.values
              .map(
                (plan) => DropdownMenuItem(
                  value: plan,
                  child: Text('${plan.rate}%'),
                ),
              )
              .toList(),
          onChanged: actionLoading
              ? null
              : (plan) {
                  if (plan != null) {
                    context.read<SettlementsCubit>().updateCommission(row, plan);
                  }
                },
        ),
        Gap(5.h),
        Text(
          'settlements.commission_future'.tr(),
          style: TextStyles.cairo12greyBlueRegular,
        ),
        if (row.commissionHistory.isNotEmpty) ...[
          Gap(8.h),
          Text(
            'settlements.commission_history'.tr(),
            style: TextStyles.cairo14DarkBlueBold,
          ),
          Gap(4.h),
          ...row.commissionHistory.take(3).map(
            (change) => Padding(
              padding: EdgeInsets.only(bottom: 3.h),
              child: Text(
                '${(change.rate * 100).toStringAsFixed(0)}% · ${DateFormat.yMMMd().format(change.effectiveAt)}',
                style: TextStyles.cairo12DarkBlueRegular,
              ),
            ),
          ),
        ],
        Gap(18.h),
        if (row.status == SettlementStatus.paid)
          _paidSummary(row)
        else
          AppTextButton(
            text: 'settlements.mark_paid'.tr(),
            prefixIcon: const Icon(Icons.check_circle_outline, color: Colors.white),
            isLoading: actionLoading,
            onPressed: !row.bankReady || row.amountDue <= 0 || actionLoading
                ? null
                : () => _showPayDialog(row),
          ),
        if (row.status == SettlementStatus.pending && !row.bankReady) ...[
          Gap(6.h),
          Text(
            'settlements.verify_bank_first'.tr(),
            style: TextStyles.cairo14RedBold,
          ),
        ],
      ],
    ),
  );

  Widget _breakdown(SettlementRowModel row) => Column(
    children: [
      _line('settlements.gross_sales'.tr(), row.grossSales),
      _line('settlements.labees_commission'.tr(), -row.commissionAmount),
      _line('settlements.refunds'.tr(), -row.refundDeduction),
      const Divider(),
      _line('settlements.amount_owed'.tr(), row.amountDue, strong: true),
    ],
  );

  Widget _line(String label, double value, {bool strong = false}) => Padding(
    padding: EdgeInsets.symmetric(vertical: 5.h),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: strong
                ? TextStyles.cairo14DarkBlueBold
                : TextStyles.cairo14greyBlueRegular,
          ),
        ),
        Text(
          _qar(value),
          style: strong
              ? TextStyles.cairo16DarkBlueMedium
              : TextStyles.cairo14DarkBlueMedium,
        ),
      ],
    ),
  );

  Widget _sectionHeader(String title, IconData icon) => Row(
    children: [
      Icon(icon, size: 18.sp, color: AppColors.mainDarkBlueColor),
      Gap(7.w),
      Text(title, style: TextStyles.cairo16DarkBlueMedium),
    ],
  );

  Widget _bankSummary(SettlementRowModel row) {
    final bank = row.bankDetails;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      color: AppColors.offWhiteColor,
      child: Text(
        bank.bankName == null
            ? 'settlements.no_bank'.tr()
            : '${bank.bankName} · ${bank.accountName}\n${bank.iban ?? bank.fawranNumber ?? ''}\n${bank.verified ? 'settlements.verified'.tr() : 'settlements.not_verified'.tr()}',
        style: TextStyles.cairo13DarkBlueSemiBold,
      ),
    );
  }

  Widget _paidSummary(SettlementRowModel row) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: AppColors.approvedBadgeBg,
      borderRadius: BorderRadius.circular(8.r),
    ),
    child: Text(
      '${'settlements.transfer_reference'.tr()}: ${row.transferReference}\n${'settlements.paid_on'.tr()}: ${DateFormat.yMMMd().format(row.paidAt!)}',
      style: TextStyles.cairo14DarkBlueMedium,
    ),
  );

  Future<void> _showBankDialog(SettlementRowModel row) async {
    final bankName = TextEditingController(text: row.bankDetails.bankName);
    final accountName = TextEditingController(text: row.bankDetails.accountName);
    final iban = TextEditingController(text: row.bankDetails.iban);
    final fawran = TextEditingController(text: row.bankDetails.fawranNumber);
    final formKey = GlobalKey<FormState>();
    var verified = row.bankDetails.verified;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('settlements.bank_details'.tr()),
          content: SizedBox(
            width: 460.w,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    AppTextFormField(
                      hintText: 'settlements.bank_name'.tr(),
                      controller: bankName,
                      validator: _required,
                    ),
                    Gap(10.h),
                    AppTextFormField(
                      hintText: 'settlements.account_name'.tr(),
                      controller: accountName,
                      validator: _required,
                    ),
                    Gap(10.h),
                    AppTextFormField(
                      hintText: 'settlements.iban'.tr(),
                      controller: iban,
                      validator: (_) => null,
                    ),
                    Gap(10.h),
                    AppTextFormField(
                      hintText: 'settlements.fawran'.tr(),
                      controller: fawran,
                      validator: (_) => null,
                    ),
                    CheckboxListTile(
                      value: verified,
                      contentPadding: EdgeInsets.zero,
                      title: Text('settlements.bank_verified'.tr()),
                      onChanged: (value) =>
                          setDialogState(() => verified = value ?? false),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('settlements.cancel'.tr()),
            ),
            TextButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                if (iban.text.trim().isEmpty && fawran.text.trim().isEmpty) {
                  AppNotifications.showError(
                    context,
                    'settlements.iban_or_fawran'.tr(),
                  );
                  return;
                }
                Navigator.pop(dialogContext);
                this.context.read<SettlementsCubit>().updateBank(
                  row,
                  bankName: bankName.text,
                  accountName: accountName.text,
                  iban: iban.text,
                  fawranNumber: fawran.text,
                  verified: verified,
                );
              },
              child: Text('settlements.save'.tr()),
            ),
          ],
        ),
      ),
    );
    bankName.dispose();
    accountName.dispose();
    iban.dispose();
    fawran.dispose();
  }

  Future<void> _showPayDialog(SettlementRowModel row) async {
    final reference = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('settlements.mark_paid'.tr()),
        content: SizedBox(
          width: 420.w,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${row.brandName}: ${_qar(row.amountDue)}',
                  style: TextStyles.cairo16DarkBlueMedium,
                ),
                Gap(12.h),
                AppTextFormField(
                  hintText: 'settlements.transfer_reference'.tr(),
                  controller: reference,
                  validator: _required,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('settlements.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.pop(dialogContext);
              context.read<SettlementsCubit>().markPaid(row, reference.text);
            },
            child: Text('settlements.confirm_paid'.tr()),
          ),
        ],
      ),
    );
    reference.dispose();
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'settlements.required'.tr()
      : null;

  String _qar(double value) =>
      '${NumberFormat('#,##0.00').format(value)} ${'settlements.qar'.tr()}';
  String _percent(double value) => '${(value * 100).toStringAsFixed(0)}%';
}
