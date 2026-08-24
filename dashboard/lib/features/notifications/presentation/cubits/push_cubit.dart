import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/features/notifications/data/models/broadcast_request_model.dart';
import 'package:labees_dashboard/features/notifications/data/repos/push_repo_impl.dart';
import 'package:labees_dashboard/features/notifications/presentation/cubits/push_state.dart';

class PushCubit extends Cubit<PushState> {
  final PushRepoImpl _repo;

  PushCubit(this._repo) : super(const PushState.idle());

  Future<void> send(BroadcastRequestModel body) async {
    emit(const PushState.sending());
    final result = await _repo.broadcast(body);
    result.fold(
      (error) => emit(
        PushState.error(
          message: error.apiErrorModel.errorMessage ?? 'Failed to send',
        ),
      ),
      (_) => emit(const PushState.sent()),
    );
  }

  void reset() => emit(const PushState.idle());
}
