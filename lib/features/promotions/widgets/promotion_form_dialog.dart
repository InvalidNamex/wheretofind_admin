import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/core/widgets/image_source_picker.dart';
import 'package:wheretofind/data/models/promotion.dart';
import 'package:wheretofind/data/models/vendor.dart';
import 'package:wheretofind/features/home/bloc/vendor_cubit.dart';
import 'package:wheretofind/features/home/bloc/vendor_state.dart';
import 'package:wheretofind/features/promotions/bloc/promotion_cubit.dart';

/// Shows a dialog to add a new promotion or edit an existing one.
/// Pass [promotion] to enter edit mode.
void showPromotionFormDialog(BuildContext context, {Promotion? promotion}) {
  showDialog(
    context: context,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<PromotionCubit>()),
        BlocProvider.value(value: context.read<VendorCubit>()),
      ],
      child: _PromotionFormDialog(promotion: promotion),
    ),
  );
}

class _PromotionFormDialog extends StatefulWidget {
  final Promotion? promotion;

  const _PromotionFormDialog({this.promotion});

  @override
  State<_PromotionFormDialog> createState() => _PromotionFormDialogState();
}

class _PromotionFormDialogState extends State<_PromotionFormDialog> {
  final _vendorSearchController = TextEditingController();

  Vendor? _selectedVendor;
  String? _imageUrl;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isActive = true;
  bool _saving = false;
  bool _showVendorList = false;

  bool get _isEdit => widget.promotion != null;
  final _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final p = widget.promotion!;
      _imageUrl = p.imageUrl;
      _startDate = p.startDate;
      _endDate = p.endDate;
      _isActive = p.isActive;
      // Pre-populate vendor search with existing vendor name
      _vendorSearchController.text = p.vendorName ?? '';
    }
  }

  @override
  void dispose() {
    _vendorSearchController.dispose();
    super.dispose();
  }

  List<Vendor> _filteredVendors(List<Vendor> all) {
    final q = _vendorSearchController.text.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((v) {
      return v.businessName.toLowerCase().contains(q) ||
          (v.businessNameEn?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now());
    final firstDate = isStart ? DateTime(2020) : (_startDate ?? DateTime(2020));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        // Clear end date if it's before new start date
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = null;
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _save() async {
    final locale = Localizations.localeOf(context);

    // Validate
    if (!_isEdit && _selectedVendor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.tr('select_vendor', locale))),
      );
      return;
    }
    if (_imageUrl == null || _imageUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.tr('upload_image', locale))),
      );
      return;
    }
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.tr('start_date', locale))),
      );
      return;
    }
    if (_endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.tr('end_date', locale))),
      );
      return;
    }

    setState(() => _saving = true);
    final cubit = context.read<PromotionCubit>();

    try {
      if (_isEdit) {
        await cubit.update(widget.promotion!.id, {
          'image_url': _imageUrl,
          'is_active': _isActive,
          'start_date': _startDate!.toIso8601String(),
          'end_date': _endDate!.toIso8601String(),
        });
      } else {
        await cubit.add({
          'vendor_id': _selectedVendor!.id,
          'image_url': _imageUrl,
          'is_active': _isActive,
          'start_date': _startDate!.toIso8601String(),
          'end_date': _endDate!.toIso8601String(),
        });
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title
              Text(
                AppLocale.tr(_isEdit ? 'edit_promotion' : 'add_promotion', locale),
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Vendor selector (add mode only)
              if (!_isEdit) ...[
                _VendorSelector(
                  searchController: _vendorSearchController,
                  selectedVendor: _selectedVendor,
                  showList: _showVendorList,
                  filteredVendors: (vendors) => _filteredVendors(vendors),
                  onVendorSelected: (vendor) {
                    setState(() {
                      _selectedVendor = vendor;
                      _vendorSearchController.text = vendor.businessName;
                      _showVendorList = false;
                    });
                  },
                  onClearVendor: () {
                    setState(() {
                      _selectedVendor = null;
                      _vendorSearchController.clear();
                      _showVendorList = false;
                    });
                  },
                  onSearchChanged: (_) {
                    setState(() => _showVendorList = true);
                  },
                  locale: locale,
                ),
                const SizedBox(height: 16),
              ],

              // Image picker
              Text(
                AppLocale.tr('promotion_image', locale),
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              ImageSourcePicker(
                bucket: 'banners',
                currentImageUrl: _imageUrl,
                onImageSelected: (url) => setState(() => _imageUrl = url),
              ),
              const SizedBox(height: 16),

              // Date pickers
              Row(
                children: [
                  Expanded(
                    child: _DateTile(
                      label: AppLocale.tr('start_date', locale),
                      date: _startDate,
                      dateFormat: _dateFormat,
                      onTap: () => _pickDate(isStart: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateTile(
                      label: AppLocale.tr('end_date', locale),
                      date: _endDate,
                      dateFormat: _dateFormat,
                      onTap: () => _pickDate(isStart: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Active toggle
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _isActive
                      ? AppLocale.tr('active', locale)
                      : AppLocale.tr('inactive', locale),
                ),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
              const SizedBox(height: 8),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: Text(AppLocale.tr('cancel', locale)),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(AppLocale.tr('save', locale)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Vendor selector widget
// ---------------------------------------------------------------------------
class _VendorSelector extends StatelessWidget {
  final TextEditingController searchController;
  final Vendor? selectedVendor;
  final bool showList;
  final List<Vendor> Function(List<Vendor>) filteredVendors;
  final ValueChanged<Vendor> onVendorSelected;
  final VoidCallback onClearVendor;
  final ValueChanged<String> onSearchChanged;
  final Locale locale;

  const _VendorSelector({
    required this.searchController,
    required this.selectedVendor,
    required this.showList,
    required this.filteredVendors,
    required this.onVendorSelected,
    required this.onClearVendor,
    required this.onSearchChanged,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VendorCubit, VendorState>(
      builder: (context, state) {
        final allVendors = state is VendorLoaded ? state.vendors : <Vendor>[];
        final filtered = filteredVendors(allVendors);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                labelText: AppLocale.tr('search_vendor', locale),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: selectedVendor != null
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: onClearVendor,
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
            if (showList && filtered.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: Card(
                  margin: EdgeInsets.zero,
                  elevation: 4,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final v = filtered[i];
                      return ListTile(
                        dense: true,
                        title: Text(v.businessName),
                        subtitle: v.businessNameEn != null
                            ? Text(v.businessNameEn!)
                            : null,
                        onTap: () => onVendorSelected(v),
                      );
                    },
                  ),
                ),
              ),
            if (selectedVendor != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Chip(
                  avatar: const Icon(Icons.store, size: 16),
                  label: Text(selectedVendor!.businessName),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: onClearVendor,
                ),
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Date tile widget
// ---------------------------------------------------------------------------
class _DateTile extends StatelessWidget {
  final String label;
  final DateTime? date;
  final DateFormat dateFormat;
  final VoidCallback onTap;

  const _DateTile({
    required this.label,
    required this.date,
    required this.dateFormat,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelSmall),
                  Text(
                    date != null ? dateFormat.format(date!) : '—',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
