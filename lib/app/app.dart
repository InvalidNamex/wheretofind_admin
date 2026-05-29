import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:wheretofind/app/router.dart';
import 'package:wheretofind/app/theme.dart';
import 'package:wheretofind/data/repositories/category_repository.dart';
import 'package:wheretofind/data/repositories/district_repository.dart';
import 'package:wheretofind/data/repositories/log_repository.dart';
import 'package:wheretofind/data/repositories/sub_category_repository.dart';
import 'package:wheretofind/data/repositories/image_repository.dart';
import 'package:wheretofind/data/repositories/vendor_repository.dart';
import 'package:wheretofind/data/repositories/contact_repository.dart';
import 'package:wheretofind/data/repositories/promotion_repository.dart';
import 'package:wheretofind/features/contact/cubit/contact_cubit.dart';
import 'package:wheretofind/features/promotions/bloc/promotion_cubit.dart';
import 'package:wheretofind/features/home/bloc/category_cubit.dart';
import 'package:wheretofind/features/home/bloc/district_cubit.dart';
import 'package:wheretofind/features/home/bloc/sub_category_cubit.dart';
import 'package:wheretofind/features/home/bloc/vendor_cubit.dart';
import 'package:wheretofind/features/reports/bloc/reports_cubit.dart';
import 'package:wheretofind/features/settings/cubit/locale_cubit.dart';
import 'package:wheretofind/features/settings/cubit/theme_cubit.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()..loadTheme()),
        BlocProvider(create: (_) => LocaleCubit()..loadLocale()),
        BlocProvider(
          create: (_) => DistrictCubit(repository: DistrictRepository()),
        ),
        BlocProvider(
          create: (_) => CategoryCubit(repository: CategoryRepository()),
        ),
        BlocProvider(
          create: (_) => SubCategoryCubit(repository: SubCategoryRepository()),
        ),
        BlocProvider(
          create: (_) => VendorCubit(
            repository: VendorRepository(),
            imageRepository: ImageRepository(),
          ),
        ),
        BlocProvider(create: (_) => ReportsCubit(repository: LogRepository())),
        BlocProvider(
          create: (_) => ContactCubit(repository: ContactRepository()),
        ),
        BlocProvider(
          create: (_) => PromotionCubit(repository: PromotionRepository()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          final locale = context.watch<LocaleCubit>().state;
          return MaterialApp.router(
            title: 'تطبيق الأدمن',
            debugShowCheckedModeBanner: false,
            theme: getLightTheme(locale),
            darkTheme: getDarkTheme(locale),
            themeMode: themeMode,
            locale: locale,
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
