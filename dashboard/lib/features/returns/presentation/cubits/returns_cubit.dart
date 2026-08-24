import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_list_item_model.dart';
import 'package:labees_dashboard/features/returns/data/models/update_issue_status_request_model.dart';
import 'package:labees_dashboard/features/returns/data/models/vendor_issue_list_item_model.dart';
import 'package:labees_dashboard/features/returns/data/repos/returns_repo_impl.dart';
import 'package:labees_dashboard/features/returns/presentation/cubits/returns_state.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';

class ReturnsCubit extends Cubit<ReturnsState> {
  final ReturnsRepoImpl _repo;
  final BrandService _brandService;

  static const int _pageSize = 20;

  // Admin: issues paging controller
  final PagingController<int, IssueListItemModel> pagingController =
      PagingController(firstPageKey: 1);

  // Vendor: brand-scoped issues paging controller
  final PagingController<int, VendorIssueListItemModel>
  vendorIssuesPagingController = PagingController(firstPageKey: 1);

  IssueStatus? _activeStatus;
  IssueType? _activeType;
  String? _activeSearch;

  // Vendor filters
  IssueStatus? _vendorActiveStatus;
  IssueType? _vendorActiveType;
  String? _vendorActiveSearch;

  ReturnsCubit(this._repo, this._brandService)
    : super(const ReturnsState.initial()) {
    pagingController.addPageRequestListener(_fetchPage);
    vendorIssuesPagingController.addPageRequestListener(_fetchVendorPage);
  }

  // ── Admin ────────────────────────────────────────────────────────────────────

  Future<void> _fetchPage(int pageKey) async {
    final result = await _repo.getIssues(
      page: pageKey,
      limit: _pageSize,
      status: _activeStatus?.apiValue,
      type: _activeType?.apiValue,
      search: _activeSearch,
    );

    result.fold(
      (error) => pagingController.error =
          error.apiErrorModel.errorMessage ?? 'Failed to load issues',
      (data) {
        final isLastPage =
            (data.pagination.page ?? pageKey) >=
            (data.pagination.totalPages ?? 1);
        if (isLastPage) {
          pagingController.appendLastPage(data.issues);
        } else {
          pagingController.appendPage(data.issues, pageKey + 1);
        }
      },
    );
  }

  void fetchIssues({IssueStatus? status, IssueType? type, String? search}) {
    _activeStatus = status;
    _activeType = type;
    _activeSearch = search;
    // `refresh()` already re-triggers the first-page request; calling
    // notifyPageRequestListeners as well would fetch the first page twice.
    pagingController.refresh();
  }

  Future<void> fetchIssueDetail(String orderId, String issueId) async {
    emit(const ReturnsState.detailLoading());

    final result = await _repo.getIssueDetail(orderId, issueId);

    result.fold(
      (error) => emit(
        ReturnsState.detailError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load issue detail',
        ),
      ),
      (issue) => emit(ReturnsState.detailSuccess(issue)),
    );
  }

  Future<void> updateIssueStatus(
    String orderId,
    String issueId,
    UpdateIssueStatusRequestModel request,
  ) async {
    emit(const ReturnsState.updateLoading());

    final result = await _repo.updateIssueStatus(orderId, issueId, request);

    result.fold(
      (error) => emit(
        ReturnsState.updateError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to update issue status',
        ),
      ),
      (issue) => emit(ReturnsState.updateSuccess(issue)),
    );
  }

  // ── Vendor ───────────────────────────────────────────────────────────────────

  Future<void> _fetchVendorPage(int pageKey) async {
    final brandId = await _brandService.ensureBrandId();
    if (brandId == null) {
      vendorIssuesPagingController.error = 'Brand not initialized';
      return;
    }

    final result = await _repo.getBrandIssues(
      brandId: brandId,
      page: pageKey,
      limit: _pageSize,
      status: _vendorActiveStatus?.apiValue,
      type: _vendorActiveType?.apiValue,
      search: _vendorActiveSearch,
    );

    result.fold(
      (error) => vendorIssuesPagingController.error =
          error.apiErrorModel.errorMessage ?? 'Failed to load issues',
      (data) {
        final isLastPage =
            (data.pagination.page ?? pageKey) >=
            (data.pagination.totalPages ?? 1);
        if (isLastPage) {
          vendorIssuesPagingController.appendLastPage(data.issues);
        } else {
          vendorIssuesPagingController.appendPage(data.issues, pageKey + 1);
        }
      },
    );
  }

  void loadVendorIssues({
    IssueStatus? status,
    IssueType? type,
    String? search,
  }) {
    _vendorActiveStatus = status;
    _vendorActiveType = type;
    _vendorActiveSearch = search;
    // `refresh()` already re-triggers the first-page request; calling
    // notifyPageRequestListeners as well would fetch the first page twice.
    vendorIssuesPagingController.refresh();
  }

  Future<void> loadIssueDetail(String orderId, String issueId) async {
    emit(const ReturnsState.issueDetailLoading());

    final result = await _repo.getIssueDetail(orderId, issueId);

    result.fold(
      (error) => emit(
        ReturnsState.issueDetailError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load issue detail',
        ),
      ),
      (issue) => emit(ReturnsState.issueDetailSuccess(issue)),
    );
  }

  Future<void> updateVendorIssueStatus(
    String orderId,
    String issueId,
    IssueStatus newStatus,
    String? internalNote,
  ) async {
    emit(const ReturnsState.updateIssueStatusLoading());

    final result = await _repo.updateIssueStatus(
      orderId,
      issueId,
      UpdateIssueStatusRequestModel(status: newStatus, adminNote: internalNote),
    );

    result.fold(
      (error) => emit(
        ReturnsState.updateIssueStatusError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to update issue status',
        ),
      ),
      (_) => emit(const ReturnsState.updateIssueStatusSuccess()),
    );
  }

  @override
  Future<void> close() {
    pagingController.dispose();
    vendorIssuesPagingController.dispose();
    return super.close();
  }
}
