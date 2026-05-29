import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/data/models/promotion.dart';
import 'package:wheretofind/features/promotions/bloc/promotion_cubit.dart';
import 'package:wheretofind/features/promotions/bloc/promotion_state.dart';
import 'package:wheretofind/features/promotions/widgets/promotion_form_dialog.dart';

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});

  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  final _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    context.read<PromotionCubit>().load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Promotion> _filter(List<Promotion> promotions) {
    if (_searchQuery.isEmpty) return promotions;
    final q = _searchQuery.toLowerCase();
    return promotions.where((p) {
      return (p.vendorName?.toLowerCase().contains(q) ?? false) ||
          (p.vendorNameEn?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  void _showDeleteConfirm(Promotion promotion) {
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
              context.read<PromotionCubit>().delete(
                    promotion.id,
                    imageUrl: promotion.imageUrl,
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

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocale.tr('promotions', locale)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: AppLocale.tr('add_promotion', locale),
            onPressed: () => showPromotionFormDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
              decoration: InputDecoration(
                labelText: AppLocale.tr('search_promotions', locale),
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
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),

          // List
          Expanded(
            child: BlocBuilder<PromotionCubit, PromotionState>(
              builder: (context, state) {
                if (state is PromotionLoading || state is PromotionInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is PromotionError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => context.read<PromotionCubit>().load(),
                          child: Text(AppLocale.tr('retry', locale)),
                        ),
                      ],
                    ),
                  );
                }
                if (state is PromotionLoaded) {
                  final filtered = _filter(state.promotions);
                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(AppLocale.tr('no_promotions', locale)),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _PromotionCard(
                      promotion: filtered[i],
                      dateFormat: _dateFormat,
                      onEdit: () => showPromotionFormDialog(
                        context,
                        promotion: filtered[i],
                      ),
                      onDelete: () => _showDeleteConfirm(filtered[i]),
                      onToggleActive: () {
                        context.read<PromotionCubit>().update(
                          filtered[i].id,
                          {'is_active': !filtered[i].isActive},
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
// Promotion card
// ---------------------------------------------------------------------------
class _PromotionCard extends StatelessWidget {
  final Promotion promotion;
  final DateFormat dateFormat;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleActive;

  const _PromotionCard({
    required this.promotion,
    required this.dateFormat,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner image
          AspectRatio(
            aspectRatio: 16 / 7,
            child: CachedNetworkImage(
              imageUrl: promotion.imageUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (_, __, ___) => Container(
                color: theme.colorScheme.errorContainer,
                child: const Icon(Icons.broken_image),
              ),
            ),
          ),

          // Info row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vendor + dates
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (promotion.vendorName != null)
                        Text(
                          promotion.vendorName!,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        '${dateFormat.format(promotion.startDate)}  →  ${dateFormat.format(promotion.endDate)}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      // Active badge + toggle
                      GestureDetector(
                        onTap: onToggleActive,
                        child: Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            promotion.isActive
                                ? AppLocale.tr('active', locale)
                                : AppLocale.tr('inactive', locale),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: promotion.isActive
                                  ? Colors.green.shade800
                                  : Colors.grey.shade700,
                            ),
                          ),
                          backgroundColor: promotion.isActive
                              ? Colors.green.shade50
                              : Colors.grey.shade200,
                          side: BorderSide(
                            color: promotion.isActive
                                ? Colors.green.shade400
                                : Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Action buttons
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
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
