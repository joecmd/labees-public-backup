import 'package:freezed_annotation/freezed_annotation.dart';

part 'push_state.freezed.dart';

@freezed
sealed class PushState with _$PushState {
  const factory PushState.idle() = PushIdle;
  const factory PushState.sending() = PushSending;
  const factory PushState.sent() = PushSent;
  const factory PushState.error({required String message}) = PushError;
}
