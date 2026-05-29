import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wheretofind/data/models/vendor.dart';
import 'package:wheretofind/data/repositories/image_repository.dart';
import 'package:wheretofind/data/repositories/log_repository.dart';
import 'package:wheretofind/data/repositories/vendor_repository.dart';
import 'package:wheretofind/features/auth/login_screen.dart';
import 'package:wheretofind/features/home/home_screen.dart';
import 'package:wheretofind/features/featured_vendors/featured_vendors_screen.dart';
import 'package:wheretofind/features/promotions/promotions_screen.dart';
import 'package:wheretofind/features/splash/splash_screen.dart';
import 'package:wheretofind/data/repositories/featured_vendor_repository.dart';
import 'package:wheretofind/features/featured_vendors/bloc/featured_vendor_cubit.dart';
import 'package:wheretofind/features/vendor/bloc/vendor_detail_cubit.dart';
import 'package:wheretofind/features/vendor/vendor_detail_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/promotions',
      builder: (context, state) => const PromotionsScreen(),
    ),
    GoRoute(
      path: '/featured-vendors',
      builder: (context, state) => BlocProvider(
        create: (_) => FeaturedVendorCubit(
          repository: FeaturedVendorRepository(),
        ),
        child: const FeaturedVendorsScreen(),
      ),
    ),
    GoRoute(
      path: '/vendor/:id',
      builder: (context, state) {
        final vendorId = int.parse(state.pathParameters['id']!);
        final vendor = state.extra;
        final cubit = VendorDetailCubit(
          imageRepository: ImageRepository(),
          logRepository: LogRepository(),
          vendorRepository: VendorRepository(),
        );
        if (vendor is Vendor) {
          cubit.loadVendorDetails(vendor);
        } else {
          // extra lost (hot reload / widget inspector) — re-fetch by ID
          cubit.loadVendorById(vendorId);
        }
        return BlocProvider.value(
          value: cubit,
          child: const VendorDetailScreen(),
        );
      },
    ),
  ],
);
