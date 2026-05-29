import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/data/models/category.dart';
import 'package:wheretofind/features/home/bloc/category_cubit.dart';
import 'package:wheretofind/features/home/bloc/category_state.dart';
import 'package:wheretofind/features/home/widgets/category_form_dialog.dart';

class CategoriesTab extends StatefulWidget {
  const CategoriesTab({super.key});

  @override
  State<CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<CategoriesTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Category> _filterCategories(List<Category> categories) {
    if (_searchQuery.isEmpty) return categories;
    return categories.where((c) {
      final q = _searchQuery.toLowerCase();
      return c.categoryName.toLowerCase().contains(q) ||
          (c.categoryNameEn?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  void _showDeleteDialog(Category category) {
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
              context.read<CategoryCubit>().deleteCategory(category.id);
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
          child: BlocBuilder<CategoryCubit, CategoryState>(
            builder: (context, state) {
              if (state is CategoryLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is CategoryError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => context.read<CategoryCubit>().load(),
                        child: Text(AppLocale.tr('retry', locale)),
                      ),
                    ],
                  ),
                );
              }
              if (state is CategoryLoaded) {
                final filtered = _filterCategories(state.categories);
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(AppLocale.tr('no_results', locale)),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => context.read<CategoryCubit>().load(),
                  child: ListView.builder(
                    itemCount: filtered.length,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemBuilder: (context, index) {
                      final category = filtered[index];
                      return Card(
                        child: ListTile(
                          leading: category.categoryImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: CachedNetworkImage(
                                    imageUrl: category.categoryImage!,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) =>
                                        const Icon(Icons.image, size: 50),
                                  ),
                                )
                              : const Icon(Icons.category, size: 50),
                          title: Text(category.localizedName(locale)),
                          subtitle: locale.languageCode == 'ar'
                              ? Text(category.categoryNameEn ?? '',
                                  style:
                                      TextStyle(color: Colors.grey.shade600))
                              : Text(category.categoryName,
                                  style:
                                      TextStyle(color: Colors.grey.shade600)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.orange),
                                onPressed: () => showCategoryFormDialog(
                                  context,
                                  category: category,
                                ),
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _showDeleteDialog(category),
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
