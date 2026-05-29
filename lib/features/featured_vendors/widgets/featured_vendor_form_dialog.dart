import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/data/models/vendor.dart';
import 'package:wheretofind/features/featured_vendors/bloc/featured_vendor_cubit.dart';
import 'package:wheretofind/features/home/bloc/vendor_cubit.dart';
import 'package:wheretofind/features/home/bloc/vendor_state.dart';

/// Shows the dialog to add or edit a featured vendor.
/// Pass [vendor] in edit mode.
void showFeaturedVendorFormDialog(BuildContext context, {Vendor? vendor}) {
  showDialog(
    context: context,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<FeaturedVendorCubit>()),
        BlocProvider.value(value: context.read<VendorCubit>()),
      ],
      child: _FeaturedVendorFormDialog(vendor: vendor),
    ),
  );
}

class _FeaturedVendorFormDialog extends StatefulWidget {
  final Vendor? vendor;

  const _FeaturedVendorFormDialog({this.vendor});

  @override
  State<_FeaturedVendorFormDialog> createState() =>
      _FeaturedVendorFormDialogState();
}

class _FeaturedVendorFormDialogState extends State<_FeaturedVendorFormDialog> {
  final _vendorSearchController = TextEditingController();
  final _priorityController = TextEditingController();

  Vendor? _selectedVendor;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isActive = true;
  bool _saving = false;
  bool _showVendorList = false;

  bool get _isEdit => widget.vendor != null;
  final _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final v = widget.vendor!;
      _startDate = v.featuredStartDate;
      _endDate = v.featuredEndDate;
      _isActive = v.isFeatured;
      _priorityController.text = v.priority?.toString() ?? '';
      _vendorSearchController.text = v.businessName;
    }
  }

  @override
  void dispose() {
    _vendorSearchController.dispose();
    _priorityController.dispose();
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
    final initial =
        isStart ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now());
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

    if (!_isEdit && _selectedVendor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.tr('select_vendor', locale))),
      );
      return;
    }

    final priorityText = _priorityController.text.trim();
    if (priorityText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.tr('priority_required', locale))),
      );
      return;
    }
    final priority = int.tryParse(priorityText);
    if (priority == null || priority <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.tr('priority_invalid', locale))),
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
    final cubit = context.read<FeaturedVendorCubit>();

    try {
      final data = {
        'priority': priority,
        'start_date': _startDate!.toIso8601String(),
        'end_date': _endDate!.toIso8601String(),
        'is_featured': _isActive,
      };

      if (_isEdit) {
        await cubit.update(widget.vendor!.id, data);
      } else {
        await cubit.addFeatured(_selectedVendor!.id, data);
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
                AppLocale.tr(
                  _isEdit ? 'edit_featured_vendor' : 'add_featured_vendor',
                  locale,
                ),
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Vendor selector (add mode only)
              if (!_isEdit) ...[
                _VendorSelector(
                  searchController: _vendorSearchController,
                  selectedVendor: _selectedVendor,
                  showList: _showVendorList,
                  filteredVendors: _filteredVendors,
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

              // Priority field
              TextField(
                controller: _priorityController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: AppLocale.tr('priority', locale),
                  hintText: AppLocale.tr('priority_hint', locale),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.sort),
                ),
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
        final allVendors =
            state is VendorLoaded ? state.vendors : <Vendor>[];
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
