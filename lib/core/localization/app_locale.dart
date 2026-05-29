import 'dart:ui';

class AppLocale {
  static const Map<String, Map<String, String>> _translations = {
    // General
    'app_title': {'ar': 'دليلك - لوحة التحكم', 'en': 'WhereToFind Admin'},
    'my_location': {'ar': 'حي', 'en': 'District'},
    'search_hint': {'ar': 'بحث...', 'en': 'Search...'},
    'all_categories': {'ar': 'الكل', 'en': 'All'},
    'all_vendors': {'ar': 'جميع المتاجر', 'en': 'All Vendors'},
    'all_districts': {'ar': 'جميع المناطق', 'en': 'All Districts'},
    'drawer_language': {'ar': 'اللغة', 'en': 'Language'},
    'drawer_theme': {'ar': 'الوضع الليلي', 'en': 'Dark Mode'},
    'drawer_rate': {'ar': 'قيّم التطبيق', 'en': 'Rate App'},
    'error_loading': {'ar': 'حدث خطأ في التحميل', 'en': 'Error loading data'},
    'no_vendors': {'ar': 'لا يوجد نتائج', 'en': 'No vendors found'},
    'retry': {'ar': 'إعادة المحاولة', 'en': 'Retry'},
    'arabic': {'ar': 'العربية', 'en': 'Arabic'},
    'english': {'ar': 'الإنجليزية', 'en': 'English'},
    'gallery': {'ar': 'معرض الصور', 'en': 'Gallery'},
    'address': {'ar': 'العنوان', 'en': 'Address'},
    'phone_numbers': {'ar': 'الأرقام', 'en': 'Phone Numbers'},
    'call': {'ar': 'اتصل', 'en': 'Call'},
    'visitors': {'ar': 'الزوار', 'en': 'Visitors'},
    'social_media': {'ar': 'التواصل الاجتماعي', 'en': 'Social Media'},
    'open_hours': {'ar': 'ساعات العمل', 'en': 'Working Hours'},
    'no_images': {'ar': 'لا توجد صور', 'en': 'No images'},
    'open_location': {'ar': 'فتح الموقع', 'en': 'Open Location'},
    'price_range': {'ar': 'نطاق السعر', 'en': 'Price Range'},

    // CRUD
    'add': {'ar': 'إضافة', 'en': 'Add'},
    'edit': {'ar': 'تعديل', 'en': 'Edit'},
    'delete': {'ar': 'حذف', 'en': 'Delete'},
    'save': {'ar': 'حفظ', 'en': 'Save'},
    'cancel': {'ar': 'إلغاء', 'en': 'Cancel'},
    'confirm_delete': {'ar': 'تأكيد الحذف', 'en': 'Confirm Delete'},
    'confirm_delete_message': {
      'ar': 'هل أنت متأكد من حذف هذا العنصر؟',
      'en': 'Are you sure you want to delete this item?',
    },
    'success': {'ar': 'تم بنجاح', 'en': 'Success'},
    'error': {'ar': 'خطأ', 'en': 'Error'},
    'loading': {'ar': 'جاري التحميل...', 'en': 'Loading...'},
    'no_results': {'ar': 'لا توجد نتائج', 'en': 'No results found'},

    // Form fields
    'name_ar': {'ar': 'الاسم بالعربية', 'en': 'Arabic Name'},
    'name_en': {'ar': 'الاسم بالإنجليزية', 'en': 'English Name'},
    'image': {'ar': 'الصورة', 'en': 'Image'},
    'upload_image': {'ar': 'رفع صورة', 'en': 'Upload Image'},
    'paste_url': {'ar': 'أو ألصق رابط الصورة', 'en': 'Or paste image URL'},
    'pick_image': {'ar': 'اختيار صورة', 'en': 'Pick Image'},
    'business_name': {'ar': 'اسم النشاط التجاري', 'en': 'Business Name'},
    'business_name_ar': {
      'ar': 'اسم النشاط بالعربية',
      'en': 'Business Name (AR)',
    },
    'business_name_en': {
      'ar': 'اسم النشاط بالإنجليزية',
      'en': 'Business Name (EN)',
    },
    'phone': {'ar': 'رقم الهاتف', 'en': 'Phone Number'},
    'phone_one': {'ar': 'رقم الهاتف الأول', 'en': 'Phone Number 1'},
    'phone_two': {'ar': 'رقم الهاتف الثاني', 'en': 'Phone Number 2'},
    'phone_three': {'ar': 'رقم الهاتف الثالث', 'en': 'Phone Number 3'},
    'phone_four': {'ar': 'رقم الهاتف الرابع', 'en': 'Phone Number 4'},
    'phone_five': {'ar': 'رقم الهاتف الخامس', 'en': 'Phone Number 5'},
    'phone_six': {'ar': 'رقم الهاتف السادس', 'en': 'Phone Number 6'},
    'phone_seven': {'ar': 'رقم الهاتف السابع', 'en': 'Phone Number 7'},
    'phone_eight': {'ar': 'رقم الهاتف الثامن', 'en': 'Phone Number 8'},
    'phone_nine': {'ar': 'رقم الهاتف التاسع', 'en': 'Phone Number 9'},
    'phone_ten': {'ar': 'رقم الهاتف العاشر', 'en': 'Phone Number 10'},
    'more_phone_numbers': {'ar': 'أرقام إضافية', 'en': 'More Phone Numbers'},
    'address_ar': {'ar': 'العنوان بالعربية', 'en': 'Address (AR)'},
    'address_en': {'ar': 'العنوان بالإنجليزية', 'en': 'Address (EN)'},
    'category': {'ar': 'الفئة', 'en': 'Category'},
    'sub_category': {'ar': 'الفئة الفرعية', 'en': 'Sub Category'},
    'district': {'ar': 'المنطقة', 'en': 'District'},
    'latitude': {'ar': 'خط العرض', 'en': 'Latitude'},
    'longitude': {'ar': 'خط الطول', 'en': 'Longitude'},
    'price_range_label': {'ar': 'نطاق السعر', 'en': 'Price Range'},
    'open_hour': {'ar': 'ساعة الفتح', 'en': 'Opening Hour'},
    'close_hour': {'ar': 'ساعة الإغلاق', 'en': 'Closing Hour'},
    'facebook': {'ar': 'فيسبوك', 'en': 'Facebook'},
    'instagram': {'ar': 'انستغرام', 'en': 'Instagram'},
    'whatsapp': {'ar': 'واتساب', 'en': 'WhatsApp'},
    'website': {'ar': 'الموقع', 'en': 'Website'},
    'website_url': {'ar': 'رابط الموقع', 'en': 'Website URL'},
    'invalid_url': {'ar': 'رابط غير صالح', 'en': 'Invalid URL'},
    'profile_photo': {'ar': 'صورة الملف الشخصي', 'en': 'Profile Photo'},
    'vendor_images': {'ar': 'صور النشاط', 'en': 'Vendor Images'},
    'add_image': {'ar': 'إضافة صورة', 'en': 'Add Image'},
    'notes': {'ar': 'ملاحظات', 'en': 'Notes'},

    // Tabs
    'categories': {'ar': 'الفئات', 'en': 'Categories'},
    'sub_categories': {'ar': 'الفئات الفرعية', 'en': 'Sub Categories'},
    'vendors': {'ar': 'المتاجر', 'en': 'Vendors'},
    'reports': {'ar': 'التقارير', 'en': 'Reports'},

    // Categories
    'add_category': {'ar': 'إضافة فئة', 'en': 'Add Category'},
    'edit_category': {'ar': 'تعديل فئة', 'en': 'Edit Category'},

    // Sub-categories
    'add_sub_category': {'ar': 'إضافة فئة فرعية', 'en': 'Add Sub Category'},
    'edit_sub_category': {'ar': 'تعديل فئة فرعية', 'en': 'Edit Sub Category'},
    'select_category': {'ar': 'اختر الفئة', 'en': 'Select Category'},
    'filter_by_category': {'ar': 'تصفية حسب الفئة', 'en': 'Filter by Category'},
    'filter_by_sub_category': {
      'ar': 'تصفية حسب الفئة الفرعية',
      'en': 'Filter by Sub Category',
    },

    // Vendors
    'add_vendor': {'ar': 'إضافة متجر', 'en': 'Add Vendor'},
    'edit_vendor': {'ar': 'تعديل متجر', 'en': 'Edit Vendor'},
    'select_district': {'ar': 'اختر المنطقة', 'en': 'Select District'},
    'select_sub_category': {
      'ar': 'اختر الفئة الفرعية',
      'en': 'Select Sub Category',
    },
    'vendor_name_exists': {
      'ar': 'يوجد متجر بنفس الاسم العربي أو الإنجليزي بالفعل',
      'en': 'A vendor with the same Arabic or English name already exists',
    },

    // Contact
    'contact': {'ar': 'تواصل معنا', 'en': 'Contact Us'},
    'contact_phones': {'ar': 'أرقام الهاتف', 'en': 'Phone Numbers'},
    'contact_phone_one': {'ar': 'رقم الهاتف الأول', 'en': 'Phone Number 1'},
    'contact_phone_two': {'ar': 'رقم الهاتف الثاني', 'en': 'Phone Number 2'},
    'contact_social': {'ar': 'وسائل التواصل الاجتماعي', 'en': 'Social Media'},
    'tiktok': {'ar': 'تيك توك', 'en': 'TikTok'},
    'telegram': {'ar': 'تيليجرام', 'en': 'Telegram'},
    'contact_email_section': {'ar': 'البريد الإلكتروني', 'en': 'Email'},
    'contact_email': {'ar': 'البريد الإلكتروني', 'en': 'Email Address'},
    'invalid_email': {'ar': 'بريد إلكتروني غير صالح', 'en': 'Invalid email address'},

    // Reports
    'total_views': {'ar': 'إجمالي المشاهدات', 'en': 'Total Views'},
    'daily_views': {'ar': 'المشاهدات اليومية', 'en': 'Daily Views'},
    'top_vendors': {'ar': 'الأكثر مشاهدة', 'en': 'Top Vendors'},
    'average_daily': {'ar': 'المتوسط اليومي', 'en': 'Daily Average'},
    'unique_vendors': {'ar': 'متاجر فريدة', 'en': 'Unique Vendors'},
    'date_from': {'ar': 'من تاريخ', 'en': 'From'},
    'date_to': {'ar': 'إلى تاريخ', 'en': 'To'},
    'last_30_days': {'ar': 'آخر 30 يوم', 'en': 'Last 30 Days'},
    'no_data': {'ar': 'لا توجد بيانات', 'en': 'No data available'},
    'views': {'ar': 'مشاهدة', 'en': 'views'},

    // Promotions
    'promotions': {'ar': 'العروض', 'en': 'Promotions'},
    'add_promotion': {'ar': 'إضافة عرض', 'en': 'Add Promotion'},
    'edit_promotion': {'ar': 'تعديل العرض', 'en': 'Edit Promotion'},
    'promotion_image': {'ar': 'صورة العرض', 'en': 'Promotion Image'},
    'start_date': {'ar': 'تاريخ البداية', 'en': 'Start Date'},
    'end_date': {'ar': 'تاريخ النهاية', 'en': 'End Date'},
    'active': {'ar': 'نشط', 'en': 'Active'},
    'inactive': {'ar': 'غير نشط', 'en': 'Inactive'},
    'search_vendor': {'ar': 'ابحث عن متجر...', 'en': 'Search vendor...'},
    'select_vendor': {'ar': 'يرجى اختيار متجر', 'en': 'Please select a vendor'},
    'search_promotions': {'ar': 'ابحث في العروض...', 'en': 'Search promotions...'},
    'no_promotions': {'ar': 'لا توجد عروض', 'en': 'No promotions found'},

    // Featured Vendors
    'featured_vendors': {'ar': 'المتاجر المميزة', 'en': 'Featured Vendors'},
    'add_featured_vendor': {'ar': 'إضافة متجر مميز', 'en': 'Add Featured Vendor'},
    'edit_featured_vendor': {'ar': 'تعديل المتجر المميز', 'en': 'Edit Featured Vendor'},
    'priority': {'ar': 'الأولوية', 'en': 'Priority'},
    'priority_hint': {'ar': 'أدخل رقماً أكبر من صفر', 'en': 'Enter a number greater than zero'},
    'priority_required': {'ar': 'الأولوية مطلوبة', 'en': 'Priority is required'},
    'priority_invalid': {'ar': 'يجب أن تكون الأولوية عدداً صحيحاً أكبر من صفر', 'en': 'Priority must be a non-zero integer'},
    'no_featured_vendors': {'ar': 'لا توجد متاجر مميزة', 'en': 'No featured vendors found'},
    'confirm_remove_featured': {'ar': 'إزالة من المميزة', 'en': 'Remove from Featured'},
    'confirm_remove_featured_message': {'ar': 'هل تريد إزالة هذا المتجر من قائمة المميزة؟', 'en': 'Remove this vendor from the featured list?'},
    'all_sub_categories': {'ar': 'جميع الفئات الفرعية', 'en': 'All Sub Categories'},
  };

  static String tr(String key, Locale locale) {
    final lang = locale.languageCode;
    return _translations[key]?[lang] ?? _translations[key]?['ar'] ?? key;
  }
}
