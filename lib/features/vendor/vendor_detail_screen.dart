import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/data/models/vendor.dart';
import 'package:wheretofind/features/vendor/bloc/vendor_detail_cubit.dart';
import 'package:wheretofind/features/vendor/bloc/vendor_detail_state.dart';

class VendorDetailScreen extends StatelessWidget {
  const VendorDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return BlocBuilder<VendorDetailCubit, VendorDetailState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocale.tr('vendors', locale)),
            actions: [
              if (state is VendorDetailLoaded)
                Switch(
                  value: state.vendor.isActive,
                  onChanged: (_) =>
                      context.read<VendorDetailCubit>().toggleActive(),
                ),
            ],
          ),
          body: Builder(
            builder: (context) {
              if (state is VendorDetailLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is VendorDetailError) {
                return Center(child: Text(state.message));
              }
              if (state is VendorDetailLoaded) {
                return _VendorDetailBody(state: state);
              }
              return const SizedBox.shrink();
            },
          ),
        );
      },
    );
  }
}

class _VendorDetailBody extends StatelessWidget {
  final VendorDetailLoaded state;

  const _VendorDetailBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final vendor = state.vendor;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // --- Profile header ---
        Center(
          child: Column(
            children: [
              if (vendor.profilePhoto != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                  child: CachedNetworkImage(
                    imageUrl: vendor.profilePhoto!,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.store, size: 120),
                  ),
                )
              else
                const Icon(Icons.store, size: 120),
              const SizedBox(height: 12),
              Text(
                vendor.localizedName(locale),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (vendor.localizedAddress(locale) != null) ...[
                const SizedBox(height: 4),
                Text(
                  vendor.localizedAddress(locale)!,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // --- Sub-categories ---
        if (vendor.subCategories.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: vendor.subCategories
                .map((s) => Chip(label: Text(s.localizedName(locale))))
                .toList(),
          ),
          const SizedBox(height: 12),
        ],

        // --- Visit count badge ---
        Card(
          child: ListTile(
            leading: const Icon(Icons.visibility, color: Colors.blue),
            title: Text(AppLocale.tr('visitors', locale)),
            trailing: Text(
              state.visitCount.toString(),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ),

        // --- Price range ---
        if (vendor.priceRange != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.attach_money, color: Colors.green),
              title: Text(AppLocale.tr('price_range', locale)),
              trailing: Text(
                List.generate(vendor.priceRange!, (_) => '\$').join(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),

        // --- Working Hours ---
        if (vendor.openHour != null || vendor.closeHour != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.access_time, color: Colors.orange),
              title: Text(AppLocale.tr('open_hours', locale)),
              trailing: Text(
                vendor.openHour == '00:00:00' && vendor.closeHour == '00:00:00'
                    ? '24/7'
                    : '${vendor.openHour ?? '?'} - ${vendor.closeHour ?? '?'}',
              ),
            ),
          ),

        // --- Notes ---
        if (vendor.notes != null) ...[
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.notes, color: Colors.purple),
              title: Text(AppLocale.tr('notes', locale)),
              subtitle: Text(vendor.notes!),
            ),
          ),
        ],

        // --- Address ---
        if (vendor.address != null || vendor.addressEn != null) ...[
          const SizedBox(height: 8),
          _SectionTitle(AppLocale.tr('address', locale)),
          if (vendor.address != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_city, color: Colors.teal),
                title: Text(AppLocale.tr('address_ar', locale)),
                subtitle: Text(vendor.address!),
              ),
            ),
          if (vendor.addressEn != null)
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.location_city_outlined,
                  color: Colors.teal,
                ),
                title: Text(AppLocale.tr('address_en', locale)),
                subtitle: Text(vendor.addressEn!),
              ),
            ),
        ],

        // --- Phone ---
        if (vendor.phoneNumbers.isNotEmpty) ...[
          const SizedBox(height: 8),
          _SectionTitle(AppLocale.tr('phone_numbers', locale)),
          for (final phone in vendor.phoneNumbers)
            _PhoneTile(phone: phone, locale: locale),
        ],

        // --- Social Media ---
        if (vendor.facebook != null ||
            vendor.instagram != null ||
            vendor.whatsapp != null ||
            vendor.url != null) ...[
          const SizedBox(height: 8),
          _SectionTitle(AppLocale.tr('social_media', locale)),
          if (vendor.facebook != null)
            _SocialTile(
              icon: Icons.facebook,
              label: 'Facebook',
              url: vendor.facebook!,
            ),
          if (vendor.instagram != null)
            _SocialTile(
              icon: Icons.camera_alt,
              label: 'Instagram',
              url: vendor.instagram!,
            ),
          if (vendor.whatsapp != null)
            _SocialTile(
              icon: Icons.chat,
              label: 'WhatsApp',
              url: 'https://wa.me/${vendor.whatsapp}',
            ),
          if (vendor.url != null)
            _SocialTile(
              icon: Icons.link,
              label: AppLocale.tr('website', locale),
              url: _normalizeExternalUrl(vendor.url!),
            ),
        ],

        // --- Location ---
        if (vendor.latitude != null && vendor.longitude != null) ...[
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on, color: Colors.red),
              title: Text(AppLocale.tr('open_location', locale)),
              subtitle: Text('${vendor.latitude}, ${vendor.longitude}'),
              onTap: () => _openMap(vendor),
            ),
          ),
        ],

        // --- Gallery ---
        const SizedBox(height: 8),
        _SectionTitle(AppLocale.tr('gallery', locale)),
        if (state.images.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(child: Text(AppLocale.tr('no_images', locale))),
          )
        else
          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: state.images.length,
              itemBuilder: (context, index) {
                final img = state.images[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: img.image ?? '',
                      width: 200,
                      height: 160,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => Container(
                        width: 200,
                        height: 160,
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.broken_image),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _openMap(Vendor vendor) {
    final url =
        'https://www.google.com/maps/search/?api=1&query=${vendor.latitude},${vendor.longitude}';
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  String _normalizeExternalUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _PhoneTile extends StatelessWidget {
  final String phone;
  final Locale locale;
  const _PhoneTile({required this.phone, required this.locale});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.phone, color: Colors.green),
        title: Text(phone),
        trailing: TextButton(
          onPressed: () => launchUrl(Uri.parse('tel:$phone')),
          child: Text(AppLocale.tr('call', locale)),
        ),
      ),
    );
  }
}

class _SocialTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String url;
  const _SocialTile({
    required this.icon,
    required this.label,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        onTap: () =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      ),
    );
  }
}
