import 'package:flutter_bloc/flutter_bloc.dart';

/// Prevents late async responses from emitting after a screen-scoped cubit
/// has been disposed. The network operation may still finish, but its result
/// is intentionally ignored once the owning UI has gone away.
abstract class SafeCubit<State> extends Cubit<State> {
  SafeCubit(super.initialState);

  @override
  void emit(State state) {
    if (!isClosed) super.emit(state);
  }
}
