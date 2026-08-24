import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cross_file/cross_file.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/categories/data/models/category_request_model.dart';
import 'package:labees_dashboard/features/categories/data/repos/categories_repo_impl.dart';
import 'package:labees_dashboard/features/categories/presentation/cubits/categories_state.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoriesRepoImpl _repo;

  static const int _pageSize = 20;

  final PagingController<int, CategoryModel> categoriesPagingController =
      PagingController(firstPageKey: 1);

  CategoriesCubit(this._repo) : super(const CategoriesState.initial()) {
    categoriesPagingController.addPageRequestListener(_fetchPage);
  }

  Future<String?> uploadImage(XFile image) async {
    final result = await _repo.uploadImage(image);
    return result.fold((_) => null, (url) => url);
  }

  /// Groups all currently loaded items by parentId for accordion UI rendering.
  Map<String, List<CategoryModel>> get subCategoriesByParentId {
    final items = categoriesPagingController.itemList ?? [];
    final map = <String, List<CategoryModel>>{};
    for (final item in items) {
      if (item.parent != null) {
        map.putIfAbsent(item.parent!, () => []).add(item);
      }
    }
    return map;
  }

  Future<void> _fetchPage(int pageKey) async {
    final result = await _repo.fetchCategories(page: pageKey, limit: _pageSize);

    result.fold(
      (error) {
        categoriesPagingController.error =
            error.apiErrorModel.errorMessage ?? 'Failed to load categories';
      },
      (data) {
        final categories = data.categories ?? [];
        final pagination = data.pagination;
        final currentPage = pagination?.page ?? pageKey;
        final totalPages = pagination?.totalPages ?? 1;

        if (currentPage >= totalPages) {
          categoriesPagingController.appendLastPage(categories);
        } else {
          categoriesPagingController.appendPage(categories, pageKey + 1);
        }
      },
    );
  }

  // — CRUD (stubbed pending backend confirmation) —

  /// listenWhen: listen for create states to show AppNotifications.
  Future<void> createCategory(CreateCategoryRequestModel body) async {
    emit(const CategoriesState.createLoading());
    final result = await _repo.createCategory(body);
    result.fold(
      (error) => emit(
        CategoriesState.createError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to create category',
        ),
      ),
      (_) => emit(const CategoriesState.createSuccess()),
    );
  }

  /// listenWhen: listen for update states to show AppNotifications.
  Future<void> updateCategory(
    String id,
    UpdateCategoryRequestModel body,
  ) async {
    emit(const CategoriesState.updateLoading());
    final result = await _repo.updateCategory(id, body);
    result.fold(
      (error) => emit(
        CategoriesState.updateError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to update category',
        ),
      ),
      (_) => emit(const CategoriesState.updateSuccess()),
    );
  }

  /// listenWhen: listen for delete states to show AppNotifications.
  Future<void> deleteCategory(String id) async {
    emit(const CategoriesState.deleteLoading());
    final result = await _repo.deleteCategory(id);
    result.fold(
      (error) => emit(
        CategoriesState.deleteError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to delete category',
        ),
      ),
      (_) => emit(const CategoriesState.deleteSuccess()),
    );
  }

  @override
  Future<void> close() {
    categoriesPagingController.dispose();
    return super.close();
  }
}
