import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/data/models/category.dart';
import 'package:wheretofind/data/models/sub_category.dart';
import 'package:wheretofind/data/models/vendor.dart';
import 'package:wheretofind/features/featured_vendors/bloc/featured_vendor_cubit.dart';
import 'package:wheretofind/features/featured_vendors/bloc/featured_vendor_state.dart';
import 'package:wheretofind/features/featured_vendors/widgets/featured_vendor_form_dialog.dart';
import 'package:wheretofind/features/home/bloc/category_cubit.dart';
import 'package:wheretofind/features/home/bloc/category_state.dart';
import 'package:wheretofind/features/home/bloc/sub_category_cubit.dart';
import 'package:wheretofind/features/home/bloc/sub_category_state.dart';

class FeaturedVendorsScreen extends StatefulWidget {
  const FeaturedVendorsScreen({super.key});

  @override
  State<FeaturedVendorsScreen> createState() => _FeaturedVendorsScreenState();
}

class _FeaturedVendorsScreenState extends State<FeaturedVendorsScreen> {
  Category? _selectedCategory;
  SubCategory? _selectedSubCategory;
  final _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    context.read<FeaturedVendorCubit>().load();
  }

  void _applyFilter() {
    context.read<FeaturedVendorCubit>().load(
          categoryId: _selectedCategory?.id,
          subCategoryId: _selectedSubCategory?.id,
        );
  }

  void _showRemoveConfirm(Vendor vendor) {
    final locale = Localizations.localeOf(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppLocale.tr('confirm_remove_featured', locale)),
        content: Text(AppLocale.tr('confirm_remove_featured_message', locale)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocale.tr('cancel', locale)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<FeaturedVendorCubit>().remove(vendor.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppLocale.tr('delete', locale)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocale.tr('featured_vendors', locale)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: AppLocale.tr('add_featured_vendor', locale),
            onPressed: () => showFeaturedVendorFormDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _FilterBar(
              selectedCategory: _selectedCategory,
              selectedSubCategory: _selectedSubCategory,
              onCategoryChanged: (cat) {
                setState(() {
                  _selectedCategory = cat;
                  _selectedSubCategory = null;
                });
                _applyFilter();
              },
              onSubCategoryChanged: (sub) {
                setState(() => _selectedSubCategory = sub);
                _applyFilter();
              },
            ),
          ),

          // List
          Expanded(
            child: BlocBuilder<FeaturedVendorCubit, FeaturedVendorState>(
              builder: (context, state) {
                if (state is FeaturedVendorLoading ||
                    state is FeaturedVendorInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is FeaturedVendorError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _applyFilter,
                          child: Text(AppLocale.tr('retry', locale)),
                        ),
                      ],
                    ),
                  );
                }
                if (state is FeaturedVendorLoaded) {
                  if (state.vendors.isEmpty) {
                    return Center(
                      child: Text(
                        AppLocale.tr('no_featured_vendors', locale),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: state.vendors.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _FeaturedVendorCard(
                      vendor: state.vendors[i],
                      dateFormat: _dateFormat,
                      onEdit: () => showFeaturedVendorFormDialog(
                        context,
                        vendor: state.vendors[i],
                      ),
                      onRemove: () => _showRemoveConfirm(state.vendors[i]),
                      onToggleActive: () {
                        context.read<FeaturedVendorCubit>().update(
                          state.vendors[i].id,
                          {'is_featured': !state.vendors[i].isFeatured},
                        );
                      },
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Filter bar
// ---------------------------------------------------------------------------
class _FilterBar extends StatelessWidget {
  final Category? selectedCategory;
  final SubCategory? selectedSubCategory;
  final ValueChanged<Category?> onCategoryChanged;
  final ValueChanged<SubCategory?> onSubCategoryChanged;

  const _FilterBar({
    required this.selectedCategory,
    required this.selectedSubCategory,
    required this.onCategoryChanged,
    required this.onSubCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);

    return Row(
      children: [
        // Category dropdown
        Expanded(
          child: BlocBuilder<CategoryCubit, CategoryState>(
            builder: (context, state) {
              final categories =
                  state is CategoryLoaded ? state.categories : <Category>[];
              return DropdownButtonFormField<Category?>(
                value: selectedCategory,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: AppLocale.tr('category', locale),
                  border: const OutlineInputBorder(),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                items: [
                  DropdownMenuItem<Category?>(
                    value: null,
                    child: Text(AppLocale.tr('all_categories', locale)),
                  ),
                  ...categories.map(
                    (c) => DropdownMenuItem<Category?>(
                      value: c,
                      child: Text(c.localizedName(locale)),
                    ),
                  ),
                ],
                onChanged: onCategoryChanged,
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        // Sub-category dropdown
        Expanded(
          child: BlocBuilder<SubCategoryCubit, SubCategoryState>(
            builder: (context, state) {
              final all = state is SubCategoryLoaded
                  ? state.subCategories
                  : <SubCategory>[];
              final filtered = selectedCategory == null
                  ? all
                  : all
                      .where(
                        (sc) => sc.categoryId == selectedCategory!.id,
                      )
                      .toList();

              return DropdownButtonFormField<SubCategory?>(
                value: selectedSubCategory,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: AppLocale.tr('sub_category', locale),
                  border: const OutlineInputBorder(),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                items: [
                  DropdownMenuItem<SubCategory?>(
                    value: null,
                    child: Text(AppLocale.tr('all_sub_categories', locale)),
                  ),
                  ...filtered.map(
                    (sc) => DropdownMenuItem<SubCategory?>(
                      value: sc,
                      child: Text(sc.localizedName(locale)),
                    ),
                  ),
                ],
                onChanged: onSubCategoryChanged,
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Featured vendor card
// ---------------------------------------------------------------------------
class _FeaturedVendorCard extends StatelessWidget {
  final Vendor vendor;
  final DateFormat dateFormat;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final VoidCallback onToggleActive;

  const _FeaturedVendorCard({
    required this.vendor,
    required this.dateFormat,
    required this.onEdit,
    required this.onRemove,
    required this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile photo
            if (vendor.profilePhoto != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  vendor.profilePhoto!,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.store),
                  ),
                ),
              )
            else
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.store),
              ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vendor.localizedName(locale),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  // Priority
                  Row(
                    children: [
                      const Icon(Icons.sort, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${AppLocale.tr('priority', locale)}: ${vendor.priority ?? '—'}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  // Dates
                  if (vendor.featuredStartDate != null ||
                      vendor.featuredEndDate != null)
                    Text(
                      '${vendor.featuredStartDate != null ? dateFormat.format(vendor.featuredStartDate!) : '—'}'
                      '  →  '
                      '${vendor.featuredEndDate != null ? dateFormat.format(vendor.featuredEndDate!) : '—'}',
                      style: theme.textTheme.bodySmall,
                    ),
                  const SizedBox(height: 6),
                  // Active badge
                  GestureDetector(
                    onTap: onToggleActive,
                    child: Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        vendor.isFeatured
                            ? AppLocale.tr('active', locale)
                            : AppLocale.tr('inactive', locale),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: vendor.isFeatured
                              ? Colors.green.shade800
                              : Colors.grey.shade700,
                        ),
                      ),
                      backgroundColor: vendor.isFeatured
                          ? Colors.green.shade50
                          : Colors.grey.shade200,
                      side: BorderSide(
                        color: vendor.isFeatured
                            ? Colors.green.shade400
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Actions
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: AppLocale.tr('edit', locale),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: AppLocale.tr('delete', locale),
                  onPressed: onRemove,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
