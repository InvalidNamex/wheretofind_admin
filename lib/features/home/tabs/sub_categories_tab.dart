import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/data/models/category.dart';
import 'package:wheretofind/data/models/sub_category.dart';
import 'package:wheretofind/features/home/bloc/category_cubit.dart';
import 'package:wheretofind/features/home/bloc/category_state.dart';
import 'package:wheretofind/features/home/bloc/sub_category_cubit.dart';
import 'package:wheretofind/features/home/bloc/sub_category_state.dart';
import 'package:wheretofind/features/home/widgets/sub_category_form_dialog.dart';

class SubCategoriesTab extends StatefulWidget {
  const SubCategoriesTab({super.key});

  @override
  State<SubCategoriesTab> createState() => _SubCategoriesTabState();
}

class _SubCategoriesTabState extends State<SubCategoriesTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int? _selectedCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SubCategory> _filter(List<SubCategory> list) {
    var filtered = list;
    if (_selectedCategoryId != null) {
      filtered = filtered
          .where((s) => s.categoryId == _selectedCategoryId)
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((s) {
        return s.subCategoryName.toLowerCase().contains(q) ||
            (s.subCategoryEn?.toLowerCase().contains(q) ?? false);
      }).toList();
    }
    return filtered;
  }

  void _showDeleteDialog(SubCategory sub) {
    final locale = Localizations.localeOf(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppLocale.tr('confirm_delete', locale)),
        content: Text(AppLocale.tr('confirm_delete_message', locale)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocale.tr('cancel', locale)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<SubCategoryCubit>().deleteSubCategory(
                sub.id,
                imageUrl: sub.subCategoryImage,
              );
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

    return Column(
      children: [
        // Category filter dropdown
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: BlocBuilder<CategoryCubit, CategoryState>(
            builder: (context, state) {
              final categories = state is CategoryLoaded
                  ? state.categories
                  : <Category>[];
              return DropdownButtonFormField<int?>(
                initialValue: _selectedCategoryId,
                decoration: InputDecoration(
                  labelText: AppLocale.tr('filter_by_category', locale),
                  prefixIcon: const Icon(Icons.filter_list),
                ),
                isExpanded: true,
                items: [
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text(AppLocale.tr('all_categories', locale)),
                  ),
                  ...categories.map(
                    (c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.localizedName(locale)),
                    ),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _selectedCategoryId = value),
              );
            },
          ),
        ),

        // Search bar
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: AppLocale.tr('search_hint', locale),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
        ),

        // List
        Expanded(
          child: BlocBuilder<SubCategoryCubit, SubCategoryState>(
            builder: (context, state) {
              if (state is SubCategoryLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is SubCategoryError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () =>
                            context.read<SubCategoryCubit>().load(),
                        child: Text(AppLocale.tr('retry', locale)),
                      ),
                    ],
                  ),
                );
              }
              if (state is SubCategoryLoaded) {
                final filtered = _filter(state.subCategories);
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(AppLocale.tr('no_results', locale)),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => context.read<SubCategoryCubit>().load(),
                  child: ListView.builder(
                    itemCount: filtered.length,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemBuilder: (context, index) {
                      final sub = filtered[index];
                      return Card(
                        child: ListTile(
                          leading: sub.subCategoryImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: CachedNetworkImage(
                                    imageUrl: sub.subCategoryImage!,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) =>
                                        const Icon(Icons.image, size: 50),
                                  ),
                                )
                              : const Icon(Icons.list_alt, size: 50),
                          title: Text(sub.localizedName(locale)),
                          subtitle: locale.languageCode == 'ar'
                              ? Text(
                                  sub.subCategoryEn ?? '',
                                  style: TextStyle(color: Colors.grey.shade600),
                                )
                              : Text(
                                  sub.subCategoryName,
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.orange,
                                ),
                                onPressed: () => showSubCategoryFormDialog(
                                  context,
                                  subCategory: sub,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _showDeleteDialog(sub),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}
