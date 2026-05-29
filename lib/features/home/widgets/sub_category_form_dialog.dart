import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/core/widgets/image_source_picker.dart';
import 'package:wheretofind/data/models/category.dart';
import 'package:wheretofind/data/models/sub_category.dart';
import 'package:wheretofind/features/home/bloc/category_cubit.dart';
import 'package:wheretofind/features/home/bloc/category_state.dart';
import 'package:wheretofind/features/home/bloc/sub_category_cubit.dart';

/// Shows a dialog/bottom sheet to add or edit a sub-category.
void showSubCategoryFormDialog(
  BuildContext context, {
  SubCategory? subCategory,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<SubCategoryCubit>()),
        BlocProvider.value(value: context.read<CategoryCubit>()),
      ],
      child: _SubCategoryForm(subCategory: subCategory),
    ),
  );
}

class _SubCategoryForm extends StatefulWidget {
  final SubCategory? subCategory;

  const _SubCategoryForm({this.subCategory});

  @override
  State<_SubCategoryForm> createState() => _SubCategoryFormState();
}

class _SubCategoryFormState extends State<_SubCategoryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameArController;
  late final TextEditingController _nameEnController;
  int? _selectedCategoryId;
  String? _imageUrl;
  String? _originalImageUrl;
  bool _saving = false;

  bool get _isEdit => widget.subCategory != null;

  @override
  void initState() {
    super.initState();
    _nameArController = TextEditingController(
      text: widget.subCategory?.subCategoryName ?? '',
    );
    _nameEnController = TextEditingController(
      text: widget.subCategory?.subCategoryEn ?? '',
    );
    _selectedCategoryId = widget.subCategory?.categoryId;
    _imageUrl = widget.subCategory?.subCategoryImage;
    _originalImageUrl = widget.subCategory?.subCategoryImage;
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) return;

    setState(() => _saving = true);
    final cubit = context.read<SubCategoryCubit>();

    try {
      if (_isEdit) {
        await cubit.updateSubCategory(
          id: widget.subCategory!.id,
          subCategoryName: _nameArController.text.trim(),
          subCategoryEn: _nameEnController.text.trim().isNotEmpty
              ? _nameEnController.text.trim()
              : null,
          categoryId: _selectedCategoryId!,
          subCategoryImage: _imageUrl,
          oldImageUrl: (_imageUrl != _originalImageUrl)
              ? _originalImageUrl
              : null,
        );
      } else {
        await cubit.addSubCategory(
          subCategoryName: _nameArController.text.trim(),
          subCategoryEn: _nameEnController.text.trim().isNotEmpty
              ? _nameEnController.text.trim()
              : null,
          categoryId: _selectedCategoryId!,
          subCategoryImage: _imageUrl,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Text(
                  AppLocale.tr(
                    _isEdit ? 'edit_sub_category' : 'add_sub_category',
                    locale,
                  ),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 16),

              // Parent category dropdown
              BlocBuilder<CategoryCubit, CategoryState>(
                builder: (context, state) {
                  final categories = state is CategoryLoaded
                      ? state.categories
                      : <Category>[];
                  return DropdownButtonFormField<int>(
                    initialValue: _selectedCategoryId,
                    decoration: InputDecoration(
                      labelText: AppLocale.tr('select_category', locale),
                    ),
                    isExpanded: true,
                    items: categories
                        .map(
                          (c) => DropdownMenuItem<int>(
                            value: c.id,
                            child: Text(c.localizedName(locale)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedCategoryId = value),
                    validator: (value) => value == null ? '*' : null,
                  );
                },
              ),
              const SizedBox(height: 12),

              // Arabic name
              TextFormField(
                controller: _nameArController,
                decoration: InputDecoration(
                  labelText: AppLocale.tr('name_ar', locale),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? '*' : null,
              ),
              const SizedBox(height: 12),

              // English name
              TextFormField(
                controller: _nameEnController,
                decoration: InputDecoration(
                  labelText: AppLocale.tr('name_en', locale),
                ),
              ),
              const SizedBox(height: 12),

              // Image
              ImageSourcePicker(
                bucket: 'sub_categories',
                currentImageUrl: _imageUrl,
                onImageSelected: (url) => _imageUrl = url,
              ),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(AppLocale.tr('save', locale)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
