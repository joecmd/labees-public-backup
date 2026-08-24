import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/features/home/data/models/all_categories_response_model.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/cubits/home_state.dart';

/// Pronto-style department entry point. The visual taxonomy stays complete
/// even while staging has incomplete category records; matching backend IDs
/// are used whenever available so vendor-assigned products remain connected.
class HomeCategoriesSection extends StatelessWidget {
  const HomeCategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (_, current) =>
          current is HomeCategoriesLoaded ||
          current is HomeCategoriesError ||
          current is HomeCategoriesLoading,
      builder: (context, state) {
        AllCategoriesDataModel? data;
        if (state is HomeCategoriesLoaded) data = state.categoriesData;
        return _DepartmentList(data: data);
      },
    );
  }
}

class _DepartmentList extends StatelessWidget {
  const _DepartmentList({this.data});

  final AllCategoriesDataModel? data;

  static const _definitions = <_DepartmentDefinition>[
    _DepartmentDefinition(
      name: 'Women',
      slug: 'women',
      categories: [
        ('Swimwear', 'swimwear'),
        ('Outerwear', 'women outerwear'),
        ('Shawls', 'shawls'),
        ('Kaftans', 'kaftans'),
        ('Tops', 'women tops'),
        ('Dresses', 'dresses'),
        ('Abayas', 'abayas'),
        ('Co-ords', 'women co-ords'),
        ('Bottoms', 'women bottoms'),
        ('Activewear', 'women activewear'),
      ],
    ),
    _DepartmentDefinition(
      name: 'Men',
      slug: 'men',
      categories: [
        ('Tops', 'men tops'),
        ('Outerwear', 'men outerwear'),
        ('Activewear', 'men activewear'),
      ],
    ),
    _DepartmentDefinition(
      name: 'Kids',
      slug: 'kids',
      categories: [('Boys', 'boys'), ('Girls', 'girls'), ('Baby', 'baby')],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < _definitions.length; index++) ...[
          _DepartmentBanner(
            definition: _definitions[index],
            parent: _parentFor(_definitions[index]),
            children: _childrenFor(_definitions[index]),
          ),
          if (index != _definitions.length - 1) Gap(12.h),
        ],
      ],
    );
  }

  CategoryModel _parentFor(_DepartmentDefinition definition) {
    final candidates = data?.mainCategories ?? const <CategoryModel>[];
    return candidates.cast<CategoryModel?>().firstWhere(
          (category) => _matches(category, definition.name, definition.slug),
          orElse: () => null,
        ) ??
        CategoryModel(name: definition.name, slug: definition.slug);
  }

  List<CategoryModel> _childrenFor(_DepartmentDefinition definition) {
    final parent = _parentFor(definition);
    final backendChildren = (data?.subCategories ?? const <CategoryModel>[])
        .where(
          (category) => parent.id != null && category.parentId == parent.id,
        )
        .toList();

    return definition.categories.map((item) {
      return backendChildren.cast<CategoryModel?>().firstWhere(
            (category) => _matches(category, item.$1, item.$2),
            orElse: () => null,
          ) ??
          CategoryModel(name: item.$1, slug: item.$2);
    }).toList();
  }

  bool _matches(CategoryModel? category, String name, String slug) {
    if (category == null) return false;
    String normalize(String value) =>
        value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

    final targets = [normalize(name), normalize(slug)];
    final fields = [
      normalize(category.name ?? ''),
      normalize(category.content ?? ''),
      normalize(category.slug ?? ''),
    ];

    // Match whole words/phrases. A plain substring check makes "men" match
    // "women", which previously opened the correct Men tiles under a
    // misleading SHOP WOMEN heading.
    return fields.any(
      (field) => targets.any(
        (target) =>
            target.isNotEmpty &&
            RegExp('(^| )${RegExp.escape(target)}( |\$)').hasMatch(field),
      ),
    );
  }
}

class _DepartmentBanner extends StatelessWidget {
  const _DepartmentBanner({
    required this.definition,
    required this.parent,
    required this.children,
  });

  final _DepartmentDefinition definition;
  final CategoryModel parent;
  final List<CategoryModel> children;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Shop ${definition.name}',
      child: InkWell(
        onTap: () => context.router.push(
          SubCategoryGridRoute(parent: parent, subCategories: children),
        ),
        child: SizedBox(
          height: 210.h,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CatalogAssetImage(
                imageUrl: parent.imageUrl,
                fallbackAsset: CatalogAssets.category(
                  slug: definition.slug,
                  name: definition.name,
                ),
                fit: BoxFit.cover,
                alignment: definition.slug == 'men'
                    ? Alignment.topCenter
                    : Alignment.center,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0x7A000000), Colors.transparent],
                    stops: [0, .7],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 22.w,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Text(
                    'SHOP\n${definition.name.toUpperCase()}',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Cairo',
                      fontSize: 25.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DepartmentDefinition {
  const _DepartmentDefinition({
    required this.name,
    required this.slug,
    required this.categories,
  });

  final String name;
  final String slug;
  final List<(String, String)> categories;
}
