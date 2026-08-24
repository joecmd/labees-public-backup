import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/settlements/data/models/settlement_model.dart';
import 'package:labees_dashboard/features/settlements/data/repos/settlements_repo_impl.dart';
import 'package:labees_dashboard/features/settlements/presentation/cubits/settlements_state.dart';

class SettlementsCubit extends Cubit<SettlementsState> {
  final SettlementsRepoImpl _repo;
  late String month;
  SettlementsDataModel? _data;
  SettlementRowModel? _selected;

  SettlementsCubit(this._repo) : super(const SettlementsState.initial()) {
    final now = DateTime.now();
    month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  Future<void> load({String? selectedMonth}) async {
    if (selectedMonth != null) month = selectedMonth;
    emit(const SettlementsState.loading());
    final result = await _repo.list(month);
    result.fold(
      (error) => emit(
        SettlementsState.error(message: _message(error, 'Failed to load settlements')),
      ),
      (data) {
        _data = data;
        _selected = data.settlements.isEmpty ? null : data.settlements.first;
        _ready();
      },
    );
  }

  void select(SettlementRowModel row) {
    _selected = row;
    _ready();
  }

  Future<void> updateBank(
    SettlementRowModel row, {
    required String bankName,
    required String accountName,
    String? iban,
    String? fawranNumber,
    required bool verified,
  }) => _mutate(
    () => _repo.updateBank(row.brandId, {
      'bankName': bankName.trim(),
      'accountName': accountName.trim(),
      if (iban != null && iban.trim().isNotEmpty) 'iban': iban.trim(),
      if (fawranNumber != null && fawranNumber.trim().isNotEmpty)
        'fawranNumber': fawranNumber.trim(),
      'verified': verified,
    }),
    'Bank details saved',
    row.brandId,
  );

  Future<void> updateCommission(SettlementRowModel row, CommissionPlan plan) =>
      _mutate(
        () => _repo.updateCommission(row.brandId, _planValue(plan)),
        'Commission updated',
        row.brandId,
      );

  Future<void> markPaid(SettlementRowModel row, String reference) => _mutate(
    () => _repo.markPaid(row.brandId, month, reference),
    'Settlement marked as paid',
    row.brandId,
  );

  Future<void> _mutate(
    Future<Either<ApiErrorHandler, Unit>> Function() request,
    String success,
    String brandId,
  ) async {
    _ready(actionLoading: true);
    final result = await request();
    await result.fold(
      (error) async => emit(
        SettlementsState.actionError(message: _message(error, 'Action failed')),
      ),
      (_) async {
        final refreshed = await _repo.list(month);
        refreshed.fold(
          (_) {},
          (data) {
            _data = data;
            _selected = data.settlements
                .where((row) => row.brandId == brandId)
                .firstOrNull;
          },
        );
        emit(SettlementsState.actionSuccess(message: success));
      },
    );
    _ready();
  }

  void _ready({bool actionLoading = false}) {
    final data = _data;
    if (data == null) return;
    emit(
      SettlementsState.ready(
        data: data,
        selected: _selected,
        actionLoading: actionLoading,
      ),
    );
  }

  String _message(ApiErrorHandler error, String fallback) =>
      error.apiErrorModel.errorMessage ?? fallback;

  String _planValue(CommissionPlan plan) => switch (plan) {
    CommissionPlan.tier0 => 'tier_0',
    CommissionPlan.tier10 => 'tier_10',
    CommissionPlan.tier15 => 'tier_15',
    CommissionPlan.tier20 => 'tier_20',
    CommissionPlan.tier25 => 'tier_25',
  };
}
