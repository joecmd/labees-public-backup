import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/support/data/models/support_ticket_model.dart';
import 'package:labees_dashboard/features/support/data/repos/support_repo_impl.dart';
import 'package:labees_dashboard/features/support/presentation/cubits/support_state.dart';
import 'package:labees_dashboard/features/users/data/models/admin_user_model.dart';
import 'package:labees_dashboard/features/users/data/repos/users_repo_impl.dart';

class SupportCubit extends Cubit<SupportState> {
  final SupportRepoImpl _repo;
  final UsersRepoImpl _usersRepo;

  List<SupportTicketModel> _tickets = const [];
  List<AdminUserModel> _agents = const [];
  SupportTicketModel? _selected;
  String? status;
  String? priority;
  bool overdue = false;
  bool unassigned = false;

  SupportCubit(this._repo, this._usersRepo)
    : super(const SupportState.initial());

  Future<void> load() async {
    emit(const SupportState.loading());
    final ticketsResult = await _repo.list(
      status: status,
      priority: priority,
      overdue: overdue ? true : null,
      unassigned: unassigned ? true : null,
    );
    final adminsResult = await _usersRepo.getUsers(
      page: 1,
      limit: 100,
      role: UserRole.admin,
    );
    final superAdminsResult = await _usersRepo.getUsers(
      page: 1,
      limit: 100,
      role: UserRole.superAdmin,
    );
    ticketsResult.fold(
      (error) => emit(
        SupportState.error(
          message: error.apiErrorModel.errorMessage ?? 'Failed to load tickets',
        ),
      ),
      (tickets) {
        _tickets = tickets;
        final agents = <AdminUserModel>[];
        adminsResult.fold((_) {}, (data) => agents.addAll(data.users));
        superAdminsResult.fold((_) {}, (data) => agents.addAll(data.users));
        _agents = agents;
        _emitReady();
      },
    );
  }

  Future<void> select(String ticketId) async {
    _emitReady(actionLoading: true);
    final result = await _repo.detail(ticketId);
    result.fold(
      (error) => emit(
        SupportState.actionError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to load ticket',
        ),
      ),
      (ticket) {
        _selected = ticket;
        _emitReady();
      },
    );
    if (state is SupportActionError) _emitReady();
  }

  Future<void> applyFilters({
    String? nextStatus,
    String? nextPriority,
    bool? nextOverdue,
    bool? nextUnassigned,
  }) async {
    status = nextStatus;
    priority = nextPriority;
    overdue = nextOverdue ?? false;
    unassigned = nextUnassigned ?? false;
    _selected = null;
    await load();
  }

  Future<void> assign(String ticketId, String? agentId) =>
      _mutate(ticketId, () => _repo.assign(ticketId, agentId));

  Future<void> setPriority(String ticketId, String value) =>
      _mutate(ticketId, () => _repo.updatePriority(ticketId, value));

  Future<void> setStatus(
    String ticketId,
    String value, {
    String? resolution,
    String? notes,
  }) => _mutate(
    ticketId,
    () => _repo.updateStatus(ticketId, {
      'status': value,
      'resolution': ?resolution,
      if (notes != null && notes.isNotEmpty) 'resolutionNotes': notes,
    }),
  );

  Future<void> reply(String ticketId, String message) =>
      _mutate(ticketId, () => _repo.reply(ticketId, message));

  Future<void> _mutate(
    String ticketId,
    Future<Either<ApiErrorHandler, Unit>> Function() request,
  ) async {
    _emitReady(actionLoading: true);
    final result = await request();
    result.fold(
      (error) => emit(
        SupportState.actionError(
          message: error.apiErrorModel.errorMessage ?? 'Action failed',
        ),
      ),
      (_) async {
        final listResult = await _repo.list(
          status: status,
          priority: priority,
          overdue: overdue ? true : null,
          unassigned: unassigned ? true : null,
        );
        listResult.fold((_) {}, (items) => _tickets = items);
        await select(ticketId);
      },
    );
    if (state is SupportActionError) _emitReady();
  }

  void _emitReady({bool actionLoading = false}) {
    emit(
      SupportState.ready(
        tickets: _tickets,
        selected: _selected,
        agents: _agents,
        actionLoading: actionLoading,
      ),
    );
  }
}
