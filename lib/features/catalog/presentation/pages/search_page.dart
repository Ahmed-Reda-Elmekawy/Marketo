import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/product_card.dart';

/// Search results (frame 31): the query field, category chips, the result
/// grid and the no-results state naming the term.
class SearchPage extends StatefulWidget {
  const SearchPage({this.initialQuery = '', super.key});

  final String initialQuery;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialQuery);
  late String _query = widget.initialQuery;
  String? _categoryId;
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    setState(() => _query = '');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<CatalogCubit, CatalogState>(
          builder: (BuildContext context, CatalogState state) {
            final String needle = _query.trim().toLowerCase();
            final List<Product> results = state.products.where((Product p) {
              if (_categoryId != null && p.categoryId != _categoryId) {
                return false;
              }
              if (needle.isEmpty) {
                return false;
              }
              return p.nameEn.toLowerCase().contains(needle) ||
                  p.nameAr.toLowerCase().contains(needle) ||
                  p.sku.toLowerCase().contains(needle) ||
                  p.descriptionAr.toLowerCase().contains(needle) ||
                  p.descriptionEn.toLowerCase().contains(needle);
            }).toList(growable: false);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    6,
                    AppSpacing.xl,
                    0,
                  ),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: <Widget>[
                        CircleIconButton(
                          icon: Directionality.of(context) == TextDirection.rtl
                              ? Icons.chevron_right
                              : Icons.chevron_left,
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.catalog);
                            }
                          },
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.t('search.title'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.md,
                    AppSpacing.xl,
                    0,
                  ),
                  child: SizedBox(
                    height: 48,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      autofocus: widget.initialQuery.isEmpty,
                      textInputAction: TextInputAction.search,
                      onChanged: (String value) =>
                          setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: l10n.t('search.placeholder'),
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 20,
                          color: AppColors.muted,
                        ),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: l10n.t('common.clear'),
                                onPressed: _clear,
                                icon: const Icon(Icons.close, size: 18),
                              ),
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    children: <Widget>[
                      FilterPill(
                        label: l10n.t('home.08'),
                        selected: _categoryId == null,
                        onTap: () => setState(() => _categoryId = null),
                      ),
                      const SizedBox(width: 8),
                      for (final Category category in state.categories) ...<
                          Widget>[
                        FilterPill(
                          label: category.name(language),
                          selected: _categoryId == category.id,
                          onTap: () =>
                              setState(() => _categoryId = category.id),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (needle.isNotEmpty && results.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      0,
                      AppSpacing.xl,
                      6,
                    ),
                    child: Text(
                      l10n.t(
                        'search.resultsCount',
                        args: <String, String>{
                          'n': l10n.amount(results.length),
                        },
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                Expanded(
                  child: _body(context, results, state, l10n, needle),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    List<Product> results,
    CatalogState state,
    AppLocalizations l10n,
    String needle,
  ) {
    if (needle.isEmpty) {
      return EmptyState(
        icon: Icons.search_rounded,
        tinted: false,
        title: l10n.t('search.title'),
        message: l10n.t('search.hintRecent'),
      );
    }
    if (results.isEmpty) {
      return EmptyState(
        icon: Icons.search_rounded,
        tinted: false,
        title: l10n.t('search.noResults', args: <String, String>{
          'q': _query.trim(),
        }),
        message: l10n.t('search.noResultsBody'),
        actionLabel: l10n.t('search.clear'),
        onAction: _clear,
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        4,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.52,
      ),
      itemCount: results.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = results[index];
        return ProductCard(
          product: product,
          onTap: () => context.push(AppRoutes.productPath(product.id)),
        );
      },
    );
  }
}
