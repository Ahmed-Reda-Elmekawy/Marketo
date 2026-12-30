import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';

/// Filters (frame 19): price range, category chips, merchandising order,
/// removable applied chips and the live result count.
///
/// Size and colour facets are not shown because the catalogue carries no
/// such data, so they could not change the result count.
class FiltersPage extends StatefulWidget {
  const FiltersPage({super.key});

  @override
  State<FiltersPage> createState() => _FiltersPageState();
}

class _FiltersPageState extends State<FiltersPage> {
  late final CatalogCubit _catalog;
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  double? _min;
  double? _max;
  String? _categoryId;
  bool _bestSellers = false;
  bool _newArrivals = false;
  bool _initialised = false;

  @override
  void initState() {
    super.initState();
    _catalog = context.read<CatalogCubit>();
    final CatalogState state = _catalog.state;
    _min = state.minPrice;
    _max = state.maxPrice;
    _categoryId = state.selectedCategoryId;
    _bestSellers = state.bestSellers;
    _newArrivals = state.newArrivals;
    _minController = TextEditingController(
      text: _min == null ? '' : _min!.round().toString(),
    );
    _maxController = TextEditingController(
      text: _max == null ? '' : _max!.round().toString(),
    );
    _initialised = true;
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  double get _scaleMax {
    double top = 5000;
    for (final Product product in _catalog.state.products) {
      top = math.max(top, (product.price / 100).ceil() * 100);
    }
    return top;
  }

  int get _appliedCount {
    int count = 0;
    if (_min != null || _max != null) {
      count++;
    }
    if (_categoryId != null) {
      count++;
    }
    if (_bestSellers) {
      count++;
    }
    if (_newArrivals) {
      count++;
    }
    return count;
  }

  List<Product> _matching() {
    final CatalogState state = _catalog.state;
    return state.products.where((Product p) {
      if (_categoryId != null && p.categoryId != _categoryId) {
        return false;
      }
      if (_min != null && p.price < _min!) {
        return false;
      }
      if (_max != null && p.price > _max!) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  void _setRange(double start, double end) {
    final double top = _scaleMax;
    setState(() {
      _min = start <= 0 ? null : start.roundToDouble();
      _max = end >= top ? null : end.roundToDouble();
      _minController.text = _min == null ? '' : _min!.round().toString();
      _maxController.text = _max == null ? '' : _max!.round().toString();
    });
  }

  void _onMinChanged(String raw) {
    final double? value = double.tryParse(raw.replaceAll(',', ''));
    setState(() => _min = value);
  }

  void _onMaxChanged(String raw) {
    final double? value = double.tryParse(raw.replaceAll(',', ''));
    setState(() => _max = value);
  }

  void _clearAll() {
    setState(() {
      _min = null;
      _max = null;
      _categoryId = null;
      _bestSellers = false;
      _newArrivals = false;
      _minController.clear();
      _maxController.clear();
    });
  }

  Future<void> _pickCategory(List<Category> categories, AppLocalizations l10n) async {
    await showAppSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SheetTitle(title: l10n.t('filters.category')),
            _OptionRow(
              label: l10n.t('filters.11'),
              selected: _categoryId == null,
              onTap: () {
                setState(() => _categoryId = null);
                Navigator.of(sheetContext).pop();
              },
            ),
            for (final Category category in categories)
              _OptionRow(
                label: category.name(l10n.languageCode),
                selected: _categoryId == category.id,
                onTap: () {
                  setState(() => _categoryId = category.id);
                  Navigator.of(sheetContext).pop();
                },
              ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = l10n.languageCode;

    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (BuildContext context, CatalogState state) {
        if (!_initialised) {
          return const SizedBox.shrink();
        }
        final double top = _scaleMax;
        final double start = (_min ?? 0).clamp(0, top).toDouble();
        final double end = (_max ?? top).clamp(start, top).toDouble();
        final int count = _matching().length;
        final int applied = _appliedCount;
        final Category? selectedCategory = _categoryId == null
            ? null
            : state.categories.cast<Category?>().firstWhere(
                  (Category? c) => c?.id == _categoryId,
                  orElse: () => null,
                );

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                MarketoAppBar(
                  showBack: true,
                  title: l10n.t('filters.title'),
                  trailing: InkWell(
                    onTap: _clearAll,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Text(
                        l10n.t('filters.clearAll'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      4,
                      AppSpacing.xl,
                      AppSpacing.xl,
                    ),
                    children: <Widget>[
                      if (applied > 0) ...<Widget>[
                        Text(
                          l10n.t(
                            'filters.applied',
                            args: <String, String>{'n': '$applied'},
                          ),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            if (_categoryId != null)
                              _AppliedChip(
                                label: selectedCategory?.name(language) ??
                                    l10n.t('filters.category'),
                                onRemove: () =>
                                    setState(() => _categoryId = null),
                              ),
                            if (_min != null || _max != null)
                              _AppliedChip(
                                label: <String>[
                                  if (_min != null) l10n.amount(_min!),
                                  if (_max != null) l10n.amount(_max!),
                                ].join(' – '),
                                onRemove: () {
                                  setState(() {
                                    _min = null;
                                    _max = null;
                                    _minController.clear();
                                    _maxController.clear();
                                  });
                                },
                              ),
                            if (_bestSellers)
                              _AppliedChip(
                                label: l10n.t('filters.bestSellers'),
                                onRemove: () =>
                                    setState(() => _bestSellers = false),
                              ),
                            if (_newArrivals)
                              _AppliedChip(
                                label: l10n.t('filters.newArrivals'),
                                onRemove: () =>
                                    setState(() => _newArrivals = false),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                      ],
                      AppCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.t('filters.priceRange'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: _PriceField(
                                    label: l10n.t('filters.from'),
                                    controller: _minController,
                                    onChanged: _onMinChanged,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _PriceField(
                                    label: l10n.t('filters.to'),
                                    controller: _maxController,
                                    onChanged: _onMaxChanged,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 4,
                                activeTrackColor: AppColors.accent,
                                inactiveTrackColor: AppColors.border,
                                rangeThumbShape: const RoundRangeSliderThumbShape(
                                  enabledThumbRadius: 9,
                                ),
                                overlayShape: const RoundSliderOverlayShape(
                                  overlayRadius: 16,
                                ),
                                overlayColor: AppColors.accent.withValues(
                                  alpha: 0.12,
                                ),
                              ),
                              child: RangeSlider(
                                values: RangeValues(start, end),
                                min: 0,
                                max: top,
                                divisions: 100,
                                labels: RangeLabels(
                                  start.round().toString(),
                                  end.round().toString(),
                                ),
                                onChanged: (RangeValues values) =>
                                    _setRange(values.start, values.end),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                const Text(
                                  '0',
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                  ),
                                ),
                                Text(
                                  l10n.amount(top),
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.t('filters.category'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          FilterPill(
                            label: l10n.t('filters.11'),
                            selected: _categoryId == null,
                            onTap: () => setState(() => _categoryId = null),
                          ),
                          FilterPill(
                            label: selectedCategory?.name(language) ??
                                l10n.t('filters.category'),
                            icon: Icons.keyboard_arrow_down_rounded,
                            selected: _categoryId != null,
                            onTap: () => _pickCategory(state.categories, l10n),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppCard(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: <Widget>[
                            _ToggleRow(
                              label: l10n.t('filters.bestSellers'),
                              value: _bestSellers,
                              onChanged: (bool value) {
                                setState(() {
                                  _bestSellers = value;
                                  if (value) {
                                    _newArrivals = false;
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            _ToggleRow(
                              label: l10n.t('filters.newArrivals'),
                              value: _newArrivals,
                              onChanged: (bool value) {
                                setState(() {
                                  _newArrivals = value;
                                  if (value) {
                                    _bestSellers = false;
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  12,
                  AppSpacing.xl,
                  12,
                ),
                child: PrimaryButton(
                  label: count == 0
                      ? l10n.t('filters.noResults')
                      : l10n.t(
                          'filters.showCount',
                          args: <String, String>{'n': l10n.amount(count)},
                        ),
                  accent: true,
                  onPressed: () {
                    _catalog.applyFilters(
                      minPrice: _min,
                      maxPrice: _max,
                      bestSellers: _bestSellers,
                      newArrivals: _newArrivals,
                      categoryId: _categoryId,
                    );
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AppliedChip extends StatelessWidget {
  const _AppliedChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsetsDirectional.only(start: 12, end: 6),
      decoration: BoxDecoration(
        color: AppColors.accentTint,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.accentTintBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.accentInk,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(999),
            child: const Padding(
              padding: EdgeInsets.all(3),
              child: Icon(Icons.close, size: 13, color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceField extends StatelessWidget {
  const _PriceField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
        ],
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        ),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.accent,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: const Color(0xFF2C3E35),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SheetRow(
      title: label,
      leading: const SizedBox(width: 0),
      onTap: onTap,
      trailing: selected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 20)
          : null,
    );
  }
}
