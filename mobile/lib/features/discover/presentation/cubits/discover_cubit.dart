import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/features/home/data/models/all_products_request_model.dart';
import 'package:labees/features/home/data/repos/home_repository.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';

enum DiscoverStatus { loading, ready, error, empty }

class DiscoverState {
  const DiscoverState({
    required this.status,
    this.products = const [],
    this.message,
  });

  final DiscoverStatus status;
  final List<ProductEntity> products;
  final String? message;

  DiscoverState copyWith({
    DiscoverStatus? status,
    List<ProductEntity>? products,
    String? message,
  }) {
    return DiscoverState(
      status: status ?? this.status,
      products: products ?? this.products,
      message: message ?? this.message,
    );
  }

  factory DiscoverState.initial() =>
      const DiscoverState(status: DiscoverStatus.loading);
}

/// Feeds the full-screen "discover" scroll. Pulls product pages from the same
/// endpoint the home explore grid uses, keeps only products that actually have
/// an image (image-first feed), shuffles them, and keeps appending fresh
/// shuffled batches as the user nears the end so scrolling feels endless.
class DiscoverCubit extends SafeCubit<DiscoverState> {
  DiscoverCubit(this._homeRepo) : super(DiscoverState.initial());

  final HomeRepo _homeRepo;

  static const int _pageSize = 30;
  int _nextPage = 1;
  bool _hasMore = true;
  bool _loading = false;

  Future<void> start() => _fetch(initial: true);

  /// Called as the user approaches the end of the current list.
  Future<void> maybeLoadMore(int currentIndex) async {
    if (currentIndex >= state.products.length - 3) {
      await _fetch(initial: false);
    }
  }

  Future<void> _fetch({required bool initial}) async {
    if (_loading) return;
    _loading = true;

    // Catalogue exhausted → loop back to page 1 and reshuffle for endlessness.
    if (!_hasMore) {
      _nextPage = 1;
      _hasMore = true;
    }

    final result = await _homeRepo.getProducts(
      requestModel: AllProductsRequestModel(page: _nextPage, limit: _pageSize),
    );

    result.fold(
      (error) {
        _loading = false;
        if (initial) {
          emit(
            state.copyWith(
              status: DiscoverStatus.error,
              message:
                  error.apiErrorModel.errorMessage ?? 'Failed to load feed',
            ),
          );
        }
      },
      (response) {
        _loading = false;
        final data = response.data;
        final page = data?.products ?? [];
        final totalPages = data?.pagination?.totalPages ?? _nextPage;

        // Image-first: skip products with no usable photo.
        final entities =
            page
                .map((m) => m.toEntity())
                .where(
                  (e) =>
                      e.imagePaths.isNotEmpty && e.imagePaths.first.isNotEmpty,
                )
                .toList()
              ..shuffle();

        _hasMore = _nextPage < totalPages;
        _nextPage += 1;

        // Append the freshly-shuffled batch. We only shuffle the NEW batch (not
        // the whole list) so already-seen pages don't jump around under the
        // user mid-scroll, while each session still starts from a random order.
        final merged = [...state.products, ...entities];
        if (merged.isEmpty) {
          emit(state.copyWith(status: DiscoverStatus.empty, products: merged));
        } else {
          emit(state.copyWith(status: DiscoverStatus.ready, products: merged));
        }
      },
    );
  }
}
