import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/features/help_center/data/models/support_ticket_model.dart';
import 'package:labees/features/help_center/domain/repos/help_center_repo.dart';

class SupportTicketsState {
  const SupportTicketsState({
    this.loading = false,
    this.tickets = const [],
    this.selected,
    this.error,
  });

  final bool loading;
  final List<SupportTicketModel> tickets;
  final SupportTicketModel? selected;
  final String? error;
}

class SupportTicketsCubit extends SafeCubit<SupportTicketsState> {
  SupportTicketsCubit(this._repo) : super(const SupportTicketsState());

  final HelpCenterRepo _repo;

  Future<void> load() async {
    emit(SupportTicketsState(loading: true, tickets: state.tickets));
    final result = await _repo.getTickets();
    result.fold(
      (error) => emit(SupportTicketsState(error: error.errorMessage)),
      (tickets) => emit(SupportTicketsState(tickets: tickets)),
    );
  }

  Future<void> open(String id) async {
    emit(SupportTicketsState(loading: true, tickets: state.tickets));
    final result = await _repo.getTicket(id);
    result.fold(
      (error) => emit(
        SupportTicketsState(tickets: state.tickets, error: error.errorMessage),
      ),
      (ticket) =>
          emit(SupportTicketsState(tickets: state.tickets, selected: ticket)),
    );
  }

  Future<String?> create({
    required String type,
    required String subject,
    required String description,
  }) async {
    emit(SupportTicketsState(loading: true, tickets: state.tickets));
    final result = await _repo.createTicket(
      type: type,
      subject: subject,
      description: description,
    );
    return result.fold(
      (error) {
        emit(
          SupportTicketsState(
            tickets: state.tickets,
            error: error.errorMessage,
          ),
        );
        return null;
      },
      (id) async {
        await load();
        return id;
      },
    );
  }

  Future<bool> reply(String id, String message) async {
    final result = await _repo.addMessage(id, message);
    return result.fold(
      (error) {
        emit(
          SupportTicketsState(
            tickets: state.tickets,
            error: error.errorMessage,
          ),
        );
        return false;
      },
      (_) {
        open(id);
        return true;
      },
    );
  }
}
