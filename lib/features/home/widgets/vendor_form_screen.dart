import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/core/services/storage_service.dart';
import 'package:wheretofind/core/widgets/image_source_picker.dart';
import 'package:wheretofind/data/models/category.dart';
import 'package:wheretofind/data/models/district.dart';
import 'package:wheretofind/data/models/sub_category.dart';
import 'package:wheretofind/data/models/vendor.dart';
import 'package:wheretofind/data/repositories/image_repository.dart';
import 'package:wheretofind/features/home/bloc/category_cubit.dart';
import 'package:wheretofind/features/home/bloc/category_state.dart';
import 'package:wheretofind/features/home/bloc/district_cubit.dart';
import 'package:wheretofind/features/home/bloc/district_state.dart';
import 'package:wheretofind/features/home/bloc/sub_category_cubit.dart';
import 'package:wheretofind/features/home/bloc/sub_category_state.dart';
import 'package:wheretofind/features/home/bloc/vendor_cubit.dart';
import 'package:wheretofind/features/home/bloc/vendor_state.dart';

class _GalleryEntry {
  final int? id;
  final String url;
  const _GalleryEntry({this.id, required this.url});
}

/// Shows a full-screen dialog for adding or editing a vendor.
void showVendorFormScreen(BuildContext context, {Vendor? vendor}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'VendorForm',
    pageBuilder: (ctx, a1, a2) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<VendorCubit>()),
        BlocProvider.value(value: context.read<CategoryCubit>()),
        BlocProvider.value(value: context.read<SubCategoryCubit>()),
        BlocProvider.value(value: context.read<DistrictCubit>()),
      ],
      child: _VendorFormScreen(vendor: vendor),
    ),
  );
}

class _VendorFormScreen extends StatefulWidget {
  final Vendor? vendor;

  const _VendorFormScreen({this.vendor});

  @override
  State<_VendorFormScreen> createState() => _VendorFormScreenState();
}

class _VendorFormScreenState extends State<_VendorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  bool _isOpen24Hours = false;

  late final TextEditingController _nameAr;
  late final TextEditingController _nameEn;
  final List<TextEditingController> _phoneControllers = [];
  late final TextEditingController _facebook;
  late final TextEditingController _instagram;
  late final TextEditingController _whatsapp;
  late final TextEditingController _url;
  late final TextEditingController _addressAr;
  late final TextEditingController _addressEn;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  late final TextEditingController _notes;

  int? _categoryId;
  Set<int> _selectedSubCategoryIds = {};
  int? _districtId;
  int _priceRange = 1;
  TimeOfDay? _openHour;
  TimeOfDay? _closeHour;
  String? _profilePhotoUrl;
  String? _originalProfilePhotoUrl;

  final _imageRepository = ImageRepository();
  final _storageService = StorageService();
  List<_GalleryEntry> _galleryEntries = [];
  List<int> _deletedImageIds = [];
  List<String> _deletedImageUrls = [];
  bool _loadingImages = false;
  int _uploadTotalFiles = 0;
  int _uploadCompletedFiles = 0;
  String? _uploadingFileName;

  bool get _isEdit => widget.vendor != null;

  String _normalizeName(String value) => value.trim().toLowerCase();

  bool _hasDuplicateVendorName(List<Vendor> existingVendors) {
    final currentArabic = _normalizeName(_nameAr.text);
    final currentEnglish = _normalizeName(_nameEn.text);

    for (final vendor in existingVendors) {
      final existingArabic = _normalizeName(vendor.businessName);
      if (currentArabic.isNotEmpty && currentArabic == existingArabic) {
        return true;
      }

      final existingEnglish = _normalizeName(vendor.businessNameEn ?? '');
      if (currentEnglish.isNotEmpty && currentEnglish == existingEnglish) {
        return true;
      }
    }

    return false;
  }

  @override
  void initState() {
    super.initState();
    final v = widget.vendor;
    _nameAr = TextEditingController(text: v?.businessName ?? '');
    _nameEn = TextEditingController(text: v?.businessNameEn ?? '');
    final existingPhones = v?.phoneNumbers ?? [];
    if (existingPhones.isEmpty) {
      _phoneControllers.add(TextEditingController());
    } else {
      for (final number in existingPhones) {
        _phoneControllers.add(TextEditingController(text: number));
      }
    }
    _facebook = TextEditingController(text: v?.facebook ?? '');
    _instagram = TextEditingController(text: v?.instagram ?? '');
    _whatsapp = TextEditingController(text: v?.whatsapp ?? '');
    _url = TextEditingController(text: v?.url ?? '');
    _addressAr = TextEditingController(text: v?.address ?? '');
    _addressEn = TextEditingController(text: v?.addressEn ?? '');
    _lat = TextEditingController(
      text: v?.latitude != null ? v!.latitude.toString() : '',
    );
    _lng = TextEditingController(
      text: v?.longitude != null ? v!.longitude.toString() : '',
    );
    _notes = TextEditingController(text: v?.notes ?? '');
    _categoryId = v?.categoryId;
    _selectedSubCategoryIds = v?.subCategories.map((s) => s.id).toSet() ?? {};
    _districtId = v?.districtId;
    _priceRange = v?.priceRange ?? 1;
    _profilePhotoUrl = v?.profilePhoto;
    _originalProfilePhotoUrl = v?.profilePhoto;

    if (v?.openHour != null) {
      final parts = v!.openHour!.split(':');
      _openHour = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 0,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }
    if (v?.closeHour != null) {
      final parts = v!.closeHour!.split(':');
      _closeHour = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 0,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }
    _isOpen24Hours = v?.openHour == '00:00:00' && v?.closeHour == '00:00:00';

    if (_isEdit) {
      _loadExistingImages();
    }
  }

  @override
  void dispose() {
    _nameAr.dispose();
    _nameEn.dispose();
    for (final c in _phoneControllers) {
      c.dispose();
    }
    _facebook.dispose();
    _instagram.dispose();
    _whatsapp.dispose();
    _url.dispose();
    _addressAr.dispose();
    _addressEn.dispose();
    _lat.dispose();
    _lng.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _timeToString(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

  Future<void> _pickTime({required bool isOpen}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: (isOpen ? _openHour : _closeHour) ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isOpen) {
          _openHour = picked;
        } else {
          _closeHour = picked;
        }
      });
    }
  }

  Future<void> _loadExistingImages() async {
    setState(() => _loadingImages = true);
    try {
      final images = await _imageRepository.fetchImages(widget.vendor!.id);
      if (mounted) {
        setState(() {
          _galleryEntries = images
              .where((img) => img.image != null)
              .map((img) => _GalleryEntry(id: img.id, url: img.image!))
              .toList();
          _loadingImages = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingImages = false);
    }
  }

  Future<void> _addGalleryImage() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
    );
    if (result == null || result.files.isEmpty) return;

    setState(() {
      _loadingImages = true;
      _uploadTotalFiles = result.files.length;
      _uploadCompletedFiles = 0;
      _uploadingFileName = null;
    });
    try {
      for (final picked in result.files) {
        try {
          if (mounted) {
            setState(() => _uploadingFileName = picked.name);
          }
          final bytes = await _readPickedFileBytes(picked);
          final ext = picked.extension?.toLowerCase();
          final url = await _storageService
              .uploadImage(
                bucket: 'images',
                fileName: picked.name,
                bytes: bytes,
                mimeType: _mimeTypeForExtension(ext),
              )
              .timeout(const Duration(seconds: 30));
          if (mounted) {
            setState(() => _galleryEntries.add(_GalleryEntry(url: url)));
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to upload ${picked.name}: $e')),
            );
          }
        } finally {
          if (mounted) {
            setState(() => _uploadCompletedFiles++);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() {
          _loadingImages = false;
          _uploadingFileName = null;
        });
      }
    }
  }

  Future<Uint8List> _readPickedFileBytes(PlatformFile picked) async {
    if (picked.bytes != null) {
      return picked.bytes!;
    }
    final path = picked.path;
    if (path == null) {
      throw Exception('Could not read selected file bytes');
    }
    return File(path).readAsBytes();
  }

  String _mimeTypeForExtension(String? extension) {
    switch (extension) {
      case 'pdf':
        return 'application/pdf';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  bool _isPdfUrl(String url) {
    final parsed = Uri.tryParse(url);
    final path = parsed?.path.toLowerCase() ?? url.toLowerCase();
    return path.endsWith('.pdf');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_isEdit) {
      final vendorState = context.read<VendorCubit>().state;
      if (vendorState is VendorLoaded &&
          _hasDuplicateVendorName(vendorState.vendors)) {
        final locale = Localizations.localeOf(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocale.tr('vendor_name_exists', locale))),
        );
        return;
      }
    }

    setState(() => _saving = true);
    final cubit = context.read<VendorCubit>();

    final data = <String, dynamic>{
      'business_name': _nameAr.text.trim(),
      'business_name_en': _nameEn.text.trim().isNotEmpty
          ? _nameEn.text.trim()
          : null,
      'phone_numbers': jsonEncode(
        _phoneControllers
            .map((c) => c.text.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
      ),
      'facebook': _facebook.text.trim().isNotEmpty
          ? _facebook.text.trim()
          : null,
      'instagram': _instagram.text.trim().isNotEmpty
          ? _instagram.text.trim()
          : null,
      'whatsapp': _whatsapp.text.trim().isNotEmpty
          ? _whatsapp.text.trim()
          : null,
        'url': _url.text.trim().isNotEmpty ? _url.text.trim() : null,
      'address': _addressAr.text.trim().isNotEmpty
          ? _addressAr.text.trim()
          : null,
      'address_en': _addressEn.text.trim().isNotEmpty
          ? _addressEn.text.trim()
          : null,
      'category_id': _categoryId,
      'district': _districtId,
      'profile_photo': _profilePhotoUrl,
      'price_range': _priceRange,
        'open_hour': _isOpen24Hours
          ? '00:00:00'
          : (_openHour != null ? _timeToString(_openHour!) : null),
        'close_hour': _isOpen24Hours
            ? '00:00:00'
          : (_closeHour != null ? _timeToString(_closeHour!) : null),
      'latitude': _lat.text.trim().isNotEmpty
          ? double.tryParse(_lat.text.trim())
          : null,
      'longitude': _lng.text.trim().isNotEmpty
          ? double.tryParse(_lng.text.trim())
          : null,
      'notes': _notes.text.trim().isNotEmpty ? _notes.text.trim() : null,
    };

    try {
      final newImageUrls = _galleryEntries
          .where((e) => e.id == null)
          .map((e) => e.url)
          .toList();
      if (_isEdit) {
        await cubit.updateVendorWithImages(
          widget.vendor!.id,
          data,
          newImageUrls,
          _deletedImageIds,
          _deletedImageUrls,
          _selectedSubCategoryIds.toList(),
          oldProfilePhotoUrl: (_profilePhotoUrl != _originalProfilePhotoUrl)
              ? _originalProfilePhotoUrl
              : null,
        );
      } else {
        await cubit.addVendorWithImages(
          data,
          newImageUrls,
          _selectedSubCategoryIds.toList(),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocale.tr(_isEdit ? 'edit_vendor' : 'add_vendor', locale),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    AppLocale.tr('save', locale),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- Basic Info ---
            _sectionHeader(AppLocale.tr('business_name', locale)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameAr,
              decoration: InputDecoration(
                labelText: AppLocale.tr('business_name_ar', locale),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? '*' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameEn,
              decoration: InputDecoration(
                labelText: AppLocale.tr('business_name_en', locale),
              ),
            ),

            const SizedBox(height: 20),
            // --- Category & Sub-category ---
            _sectionHeader(AppLocale.tr('category', locale)),
            const SizedBox(height: 8),
            BlocBuilder<CategoryCubit, CategoryState>(
              builder: (context, state) {
                final categories = state is CategoryLoaded
                    ? state.categories
                    : <Category>[];
                return DropdownButtonFormField<int>(
                  initialValue: _categoryId,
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
                  onChanged: (value) {
                    setState(() {
                      _categoryId = value;
                      _selectedSubCategoryIds = {};
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            BlocBuilder<SubCategoryCubit, SubCategoryState>(
              builder: (context, state) {
                final subs = state is SubCategoryLoaded
                    ? state.subCategories
                          .where((s) => s.categoryId == _categoryId)
                          .toList()
                    : <SubCategory>[];
                if (subs.isEmpty) return const SizedBox.shrink();
                return Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: subs
                      .map(
                        (s) => FilterChip(
                          label: Text(s.localizedName(locale)),
                          selected: _selectedSubCategoryIds.contains(s.id),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedSubCategoryIds.add(s.id);
                              } else {
                                _selectedSubCategoryIds.remove(s.id);
                              }
                            });
                          },
                        ),
                      )
                      .toList(),
                );
              },
            ),

            const SizedBox(height: 20),
            // --- District ---
            _sectionHeader(AppLocale.tr('district', locale)),
            const SizedBox(height: 8),
            BlocBuilder<DistrictCubit, DistrictState>(
              builder: (context, state) {
                final districts = state is DistrictLoaded
                    ? state.districts
                    : <District>[];
                return DropdownButtonFormField<int>(
                  initialValue: _districtId,
                  decoration: InputDecoration(
                    labelText: AppLocale.tr('select_district', locale),
                  ),
                  isExpanded: true,
                  items: districts
                      .map(
                        (d) => DropdownMenuItem<int>(
                          value: d.id,
                          child: Text(d.localizedName(locale)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _districtId = value),
                );
              },
            ),

            const SizedBox(height: 20),
            // --- Contact ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionHeader(AppLocale.tr('phone_numbers', locale)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: AppLocale.tr('add_phone_number', locale),
                  onPressed: () {
                    setState(() {
                      _phoneControllers.add(TextEditingController());
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < _phoneControllers.length; i++) ...[
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _phoneControllers[i],
                      decoration: InputDecoration(
                        labelText: '${AppLocale.tr('phone_number', locale)} ${i + 1}',
                        prefixIcon: const Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                  if (_phoneControllers.length > 1)
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _phoneControllers[i].dispose();
                          _phoneControllers.removeAt(i);
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            const SizedBox(height: 20),
            _sectionHeader(AppLocale.tr('social_media', locale)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _facebook,
              decoration: InputDecoration(
                labelText: AppLocale.tr('facebook', locale),
                prefixIcon: const Icon(Icons.facebook),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _instagram,
              decoration: InputDecoration(
                labelText: AppLocale.tr('instagram', locale),
                prefixIcon: const Icon(Icons.camera_alt),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _whatsapp,
              decoration: InputDecoration(
                labelText: AppLocale.tr('whatsapp', locale),
                prefixIcon: const Icon(Icons.chat),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _url,
              decoration: InputDecoration(
                labelText: AppLocale.tr('website_url', locale),
                prefixIcon: const Icon(Icons.link),
              ),
              keyboardType: TextInputType.url,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                final uri = Uri.tryParse(text);
                if (uri == null || uri.host.isEmpty) {
                  return AppLocale.tr('invalid_url', locale);
                }
                return null;
              },
            ),

            const SizedBox(height: 20),
            // --- Address ---
            _sectionHeader(AppLocale.tr('address', locale)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _addressAr,
              decoration: InputDecoration(
                labelText: AppLocale.tr('address_ar', locale),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressEn,
              decoration: InputDecoration(
                labelText: AppLocale.tr('address_en', locale),
              ),
            ),

            const SizedBox(height: 20),
            // --- Location ---
            _sectionHeader(AppLocale.tr('open_location', locale)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lat,
                    decoration: InputDecoration(
                      labelText: AppLocale.tr('latitude', locale),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _lng,
                    decoration: InputDecoration(
                      labelText: AppLocale.tr('longitude', locale),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            // --- Price & Hours ---
            _sectionHeader(AppLocale.tr('price_range_label', locale)),
            const SizedBox(height: 8),
            Slider(
              value: _priceRange.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: _priceRange.toString(),
              onChanged: (v) => setState(() => _priceRange = v.round()),
            ),

            const SizedBox(height: 12),
            CheckboxListTile(
              value: _isOpen24Hours,
              contentPadding: EdgeInsets.zero,
              title: const Text('Open 24/7'),
              onChanged: (value) {
                setState(() {
                  _isOpen24Hours = value ?? false;
                });
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isOpen24Hours
                        ? null
                        : () => _pickTime(isOpen: true),
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      _isOpen24Hours
                          ? '24/7'
                          : _openHour != null
                          ? _openHour!.format(context)
                          : AppLocale.tr('open_hour', locale),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isOpen24Hours
                        ? null
                        : () => _pickTime(isOpen: false),
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      _isOpen24Hours
                          ? '24/7'
                          : _closeHour != null
                          ? _closeHour!.format(context)
                          : AppLocale.tr('close_hour', locale),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            // --- Notes ---
            _sectionHeader(AppLocale.tr('notes', locale)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notes,
              decoration: InputDecoration(
                labelText: AppLocale.tr('notes', locale),
                prefixIcon: const Icon(Icons.notes),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              minLines: 2,
              keyboardType: TextInputType.multiline,
            ),

            const SizedBox(height: 20),
            // --- Profile Photo ---
            _sectionHeader(AppLocale.tr('profile_photo', locale)),
            const SizedBox(height: 8),
            ImageSourcePicker(
              bucket: 'profile',
              currentImageUrl: _profilePhotoUrl,
              onImageSelected: (url) => _profilePhotoUrl = url,
            ),

            const SizedBox(height: 20),
            // --- Gallery ---
            _sectionHeader(AppLocale.tr('vendor_images', locale)),
            const SizedBox(height: 8),
            if (_loadingImages)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LinearProgressIndicator(
                      value: _uploadTotalFiles > 0
                          ? _uploadCompletedFiles / _uploadTotalFiles
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _uploadTotalFiles > 0
                          ? 'Uploading ${_uploadCompletedFiles}/$_uploadTotalFiles files'
                          : 'Uploading...',
                      textAlign: TextAlign.center,
                    ),
                    if (_uploadingFileName != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _uploadingFileName!,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              )
            else ...[
              if (_galleryEntries.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _galleryEntries.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final entry = _galleryEntries[index];
                      final isPdf = _isPdfUrl(entry.url);
                      return Stack(
                        children: [
                          if (isPdf)
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.picture_as_pdf, color: Colors.red),
                                  SizedBox(height: 6),
                                  Text('PDF'),
                                ],
                              ),
                            )
                          else
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: entry.url,
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => Container(
                                  width: 120,
                                  height: 120,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.broken_image),
                                ),
                              ),
                            ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (entry.id != null) {
                                    _deletedImageIds.add(entry.id!);
                                    _deletedImageUrls.add(entry.url);
                                  }
                                  _galleryEntries.removeAt(index);
                                });
                              },
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(4),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _loadingImages ? null : _addGalleryImage,
                  icon: const Icon(Icons.attach_file),
                  label: Text('${AppLocale.tr('add_image', locale)} / PDF'),
                ),
              ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}
