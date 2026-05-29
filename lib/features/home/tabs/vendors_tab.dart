import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/data/models/vendor.dart';
import 'package:wheretofind/features/home/bloc/category_cubit.dart';
import 'package:wheretofind/features/home/bloc/category_state.dart';
import 'package:wheretofind/features/home/bloc/sub_category_cubit.dart';
import 'package:wheretofind/features/home/bloc/sub_category_state.dart';
import 'package:wheretofind/features/home/bloc/vendor_cubit.dart';
import 'package:wheretofind/features/home/bloc/vendor_state.dart';
import 'package:wheretofind/features/home/widgets/vendor_form_screen.dart';

class VendorsTab extends StatefulWidget {
  const VendorsTab({super.key});

  @override
  State<VendorsTab> createState() => _VendorsTabState();
}

class _VendorsTabState extends State<VendorsTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int? _selectedCategoryId;
  int? _selectedSubCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Vendor> _filter(List<Vendor> vendors) {
    return vendors.where((v) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesSearch = v.businessName.toLowerCase().contains(q) ||
            (v.businessNameEn?.toLowerCase().contains(q) ?? false);
        if (!matchesSearch) return false;
      }
      if (_selectedCategoryId != null && v.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_selectedSubCategoryId != null) {
        final hasSubCategory = v.subCategories
            .any((s) => s.id == _selectedSubCategoryId);
        if (!hasSubCategory) return false;
      }
      return true;
    }).toList();
  }

  void _showDeleteDialog(Vendor vendor) {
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
              context.read<VendorCubit>().deleteVendor(
                vendor.id,
                profilePhotoUrl: vendor.profilePhoto,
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
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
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

        // Filter row
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              // Category filter
              Expanded(
                child: BlocBuilder<CategoryCubit, CategoryState>(
                  builder: (context, state) {
                    final categories =
                        state is CategoryLoaded ? state.categories : [];
                    return DropdownButtonFormField<int?>(
                      value: _selectedCategoryId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: AppLocale.tr('filter_by_category', locale),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        isDense: true,
                      ),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(AppLocale.tr('all_categories', locale)),
                        ),
                        ...categories.map(
                          (c) => DropdownMenuItem<int?>(
                            value: c.id,
                            child: Text(
                              c.localizedName(locale),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(() {
                        _selectedCategoryId = value;
                        _selectedSubCategoryId = null;
                      }),
                    );
                  },
                ),
              ),

              const SizedBox(width: 8),

              // Sub-category filter
              Expanded(
                child: BlocBuilder<SubCategoryCubit, SubCategoryState>(
                  builder: (context, state) {
                    final subs = state is SubCategoryLoaded
                        ? state.subCategories
                            .where((s) =>
                                _selectedCategoryId == null ||
                                s.categoryId == _selectedCategoryId)
                            .toList()
                        : [];
                    return DropdownButtonFormField<int?>(
                      value: _selectedSubCategoryId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText:
                            AppLocale.tr('filter_by_sub_category', locale),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        isDense: true,
                      ),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(AppLocale.tr('all_categories', locale)),
                        ),
                        ...subs.map(
                          (s) => DropdownMenuItem<int?>(
                            value: s.id,
                            child: Text(
                              s.localizedName(locale),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => _selectedSubCategoryId = value),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // List
        Expanded(
          child: BlocBuilder<VendorCubit, VendorState>(
            builder: (context, state) {
              if (state is VendorLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is VendorError) {
                print('Error loading vendors: ${state.message}');
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => context.read<VendorCubit>().load(),
                        child: Text(AppLocale.tr('retry', locale)),
                      ),
                    ],
                  ),
                );
              }
              if (state is VendorLoaded) {
                final filtered = _filter(state.vendors);
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(AppLocale.tr('no_results', locale)),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => context.read<VendorCubit>().load(),
                  child: ListView.builder(
                    itemCount: filtered.length,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemBuilder: (context, index) {
                      final vendor = filtered[index];
                      return Card(
                        child: ListTile(
                          onTap: () => context.push(
                            '/vendor/${vendor.id}',
                            extra: vendor,
                          ),
                          leading: vendor.profilePhoto != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: CachedNetworkImage(
                                    imageUrl: vendor.profilePhoto!,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) =>
                                        const Icon(Icons.store, size: 50),
                                  ),
                                )
                              : const Icon(Icons.store, size: 50),
                          title: Text(vendor.localizedName(locale)),
                          subtitle: Text(
                            vendor.localizedAddress(locale) ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                                onPressed: () => showVendorFormScreen(
                                  context,
                                  vendor: vendor,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _showDeleteDialog(vendor),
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

