import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/core/widgets/image_source_picker.dart';
import 'package:wheretofind/data/models/category.dart';
import 'package:wheretofind/features/home/bloc/category_cubit.dart';

/// Shows a dialog/bottom sheet to add or edit a category.
/// If [category] is provided, it's an edit; otherwise, it's an add.
void showCategoryFormDialog(BuildContext context, {Category? category}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider.value(
      value: context.read<CategoryCubit>(),
      child: _CategoryForm(category: category),
    ),
  );
}

class _CategoryForm extends StatefulWidget {
  final Category? category;

  const _CategoryForm({this.category});

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameArController;
  late final TextEditingController _nameEnController;
  String? _imageUrl;
  String? _originalImageUrl;
  bool _saving = false;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameArController = TextEditingController(
      text: widget.category?.categoryName ?? '',
    );
    _nameEnController = TextEditingController(
      text: widget.category?.categoryNameEn ?? '',
    );
    _imageUrl = widget.category?.categoryImage;
    _originalImageUrl = widget.category?.categoryImage;
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final cubit = context.read<CategoryCubit>();

    try {
      if (_isEdit) {
        await cubit.updateCategory(
          id: widget.category!.id,
          categoryName: _nameArController.text.trim(),
          categoryNameEn: _nameEnController.text.trim().isNotEmpty
              ? _nameEnController.text.trim()
              : null,
          categoryImage: _imageUrl,
          oldImageUrl: (_imageUrl != _originalImageUrl)
              ? _originalImageUrl
              : null,
        );
      } else {
        await cubit.addCategory(
          categoryName: _nameArController.text.trim(),
          categoryNameEn: _nameEnController.text.trim().isNotEmpty
              ? _nameEnController.text.trim()
              : null,
          categoryImage: _imageUrl,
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
              // Title
              Center(
                child: Text(
                  AppLocale.tr(
                    _isEdit ? 'edit_category' : 'add_category',
                    locale,
                  ),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 16),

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
                bucket: 'categories',
                currentImageUrl: _imageUrl,
                onImageSelected: (url) => _imageUrl = url,
              ),
              const SizedBox(height: 16),

              // Save button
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
