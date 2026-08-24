import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_request_model.dart';
import 'package:labees_dashboard/features/coupons/data/repos/coupons_repo_impl.dart';
import 'package:labees_dashboard/features/coupons/presentation/cubits/coupons_state.dart';

class CouponsCubit extends Cubit<CouponsState> {
  final CouponsRepoImpl _repo;

  CouponsCubit(this._repo) : super(const CouponsState.initial());

  Future<void> loadCoupons() async {
    emit(const CouponsState.loading());
    final result = await _repo.fetchCoupons();
    result.fold(
      (error) => emit(
        CouponsState.error(
          message: error.apiErrorModel.errorMessage ?? 'Failed to load coupons',
        ),
      ),
      (coupons) => emit(CouponsState.success(coupons)),
    );
  }

  Future<void> createCoupon(CouponRequestModel body) async {
    emit(const CouponsState.saving());
    await _after(await _repo.createCoupon(body));
  }

  Future<void> updateCoupon(String id, CouponRequestModel body) async {
    emit(const CouponsState.saving());
    await _after(await _repo.updateCoupon(id, body));
  }

  Future<void> deleteCoupon(String id) async {
    emit(const CouponsState.saving());
    await _after(await _repo.deleteCoupon(id));
  }

  Future<void> _after(dynamic result) async {
    await result.fold(
      (error) async => emit(
        CouponsState.saveError(
          message: error.apiErrorModel.errorMessage ?? 'Save failed',
        ),
      ),
      (_) async {
        emit(const CouponsState.saved());
        await loadCoupons();
      },
    );
  }
}
