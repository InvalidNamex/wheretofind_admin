import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/features/home/bloc/category_cubit.dart';
import 'package:wheretofind/features/home/bloc/district_cubit.dart';
import 'package:wheretofind/features/home/bloc/sub_category_cubit.dart';
import 'package:wheretofind/features/home/bloc/vendor_cubit.dart';
import 'package:wheretofind/features/home/tabs/categories_tab.dart';
import 'package:wheretofind/features/home/tabs/sub_categories_tab.dart';
import 'package:wheretofind/features/home/tabs/vendors_tab.dart';
import 'package:wheretofind/features/contact/contact_tab.dart';
import 'package:wheretofind/features/home/widgets/category_form_dialog.dart';
import 'package:wheretofind/features/home/widgets/sub_category_form_dialog.dart';
import 'package:wheretofind/features/home/widgets/vendor_form_screen.dart';
import 'package:wheretofind/features/reports/bloc/reports_cubit.dart';
import 'package:wheretofind/features/reports/reports_tab.dart';
import 'package:wheretofind/features/settings/cubit/locale_cubit.dart';
import 'package:wheretofind/features/settings/cubit/theme_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<CategoryCubit>().load();
    context.read<SubCategoryCubit>().load();
    context.read<VendorCubit>().load();
    context.read<DistrictCubit>().load();
    context.read<ReportsCubit>().loadReports();
  }

  void _onFabPressed() {
    switch (_currentIndex) {
      case 0:
        showCategoryFormDialog(context);
        break;
      case 1:
        showSubCategoryFormDialog(context);
        break;
      case 2:
        showVendorFormScreen(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final themeMode = context.watch<ThemeCubit>().state;
    final isDark = themeMode == ThemeMode.dark;

    final tabs = const [
      CategoriesTab(),
      SubCategoriesTab(),
      VendorsTab(),
      ReportsTab(),
      ContactTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocale.tr('app_title', locale)),
        actions: [
          IconButton(
            icon: Text(
              locale.languageCode == 'ar' ? 'EN' : 'ع',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            tooltip: AppLocale.tr('drawer_language', locale),
            onPressed: () => context.read<LocaleCubit>().toggleLocale(),
          ),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: AppLocale.tr('drawer_theme', locale),
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          ),
        ],
        
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Text(
                AppLocale.tr('app_title', locale),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: Text(AppLocale.tr('promotions', locale)),
              onTap: () {
                Navigator.pop(context);
                context.push('/promotions');
              },
            ),
            ListTile(
              leading: const Icon(Icons.star_outline),
              title: Text(AppLocale.tr('featured_vendors', locale)),
              onTap: () {
                Navigator.pop(context);
                context.push('/featured-vendors');
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      // Show FAB only on first 3 tabs (not reports or contact)
      floatingActionButton: _currentIndex < 3
          ? FloatingActionButton(
              onPressed: _onFabPressed,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.category),
            label: AppLocale.tr('categories', locale),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt),
            label: AppLocale.tr('sub_categories', locale),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.store),
            label: AppLocale.tr('vendors', locale),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart),
            label: AppLocale.tr('reports', locale),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.contact_phone),
            label: AppLocale.tr('contact', locale),
          ),
        ],
      ),
    );
  }
}
