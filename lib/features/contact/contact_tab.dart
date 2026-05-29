import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/data/models/contact_info.dart';
import 'package:wheretofind/features/contact/cubit/contact_cubit.dart';
import 'package:wheretofind/features/contact/cubit/contact_state.dart';

class ContactTab extends StatefulWidget {
  const ContactTab({super.key});

  @override
  State<ContactTab> createState() => _ContactTabState();
}

class _ContactTabState extends State<ContactTab> {
  final _formKey = GlobalKey<FormState>();

  final _phoneOneCtrl = TextEditingController();
  final _phoneTwoCtrl = TextEditingController();
  final _facebookCtrl = TextEditingController();
  final _instagramCtrl = TextEditingController();
  final _tiktokCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _telegramCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  bool _populated = false;

  @override
  void initState() {
    super.initState();
    context.read<ContactCubit>().load();
  }

  @override
  void dispose() {
    _phoneOneCtrl.dispose();
    _phoneTwoCtrl.dispose();
    _facebookCtrl.dispose();
    _instagramCtrl.dispose();
    _tiktokCtrl.dispose();
    _whatsappCtrl.dispose();
    _telegramCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _populate(ContactInfo? info) {
    if (_populated) return;
    _populated = true;
    if (info == null) return;
    _phoneOneCtrl.text = info.phoneOne ?? '';
    _phoneTwoCtrl.text = info.phoneTwo ?? '';
    _facebookCtrl.text = info.facebook ?? '';
    _instagramCtrl.text = info.instagram ?? '';
    _tiktokCtrl.text = info.tiktok ?? '';
    _whatsappCtrl.text = info.whatsapp ?? '';
    _telegramCtrl.text = info.telegram ?? '';
    _emailCtrl.text = info.email ?? '';
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ContactCubit>().save(
          id: 1,
          phoneOne: _phoneOneCtrl.text.trim().isEmpty
              ? null
              : _phoneOneCtrl.text.trim(),
          phoneTwo: _phoneTwoCtrl.text.trim().isEmpty
              ? null
              : _phoneTwoCtrl.text.trim(),
          facebook: _facebookCtrl.text.trim().isEmpty
              ? null
              : _facebookCtrl.text.trim(),
          instagram: _instagramCtrl.text.trim().isEmpty
              ? null
              : _instagramCtrl.text.trim(),
          tiktok: _tiktokCtrl.text.trim().isEmpty
              ? null
              : _tiktokCtrl.text.trim(),
          whatsapp: _whatsappCtrl.text.trim().isEmpty
              ? null
              : _whatsappCtrl.text.trim(),
          telegram: _telegramCtrl.text.trim().isEmpty
              ? null
              : _telegramCtrl.text.trim(),
          email: _emailCtrl.text.trim().isEmpty
              ? null
              : _emailCtrl.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);

    return BlocConsumer<ContactCubit, ContactState>(
      listener: (context, state) {
        if (state is ContactLoaded) {
          _populate(state.contactInfo);
        }
        if (state is ContactSaved) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocale.tr('success', locale)),
              backgroundColor: Colors.green,
            ),
          );
        }
        if (state is ContactError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is ContactLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ContactError && state is! ContactSaving) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.message),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => context.read<ContactCubit>().load(),
                  child: Text(AppLocale.tr('retry', locale)),
                ),
              ],
            ),
          );
        }

        final isSaving = state is ContactSaving;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SectionHeader(
                  icon: Icons.phone,
                  label: AppLocale.tr('contact_phones', locale),
                ),
                const SizedBox(height: 12),
                _ContactField(
                  controller: _phoneOneCtrl,
                  label: AppLocale.tr('contact_phone_one', locale),
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                _ContactField(
                  controller: _phoneTwoCtrl,
                  label: AppLocale.tr('contact_phone_two', locale),
                  icon: Icons.phone_android,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 20),
                _SectionHeader(
                  icon: Icons.share,
                  label: AppLocale.tr('contact_social', locale),
                ),
                const SizedBox(height: 12),
                _ContactField(
                  controller: _facebookCtrl,
                  label: AppLocale.tr('facebook', locale),
                  icon: Icons.facebook,
                ),
                const SizedBox(height: 12),
                _ContactField(
                  controller: _instagramCtrl,
                  label: AppLocale.tr('instagram', locale),
                  icon: Icons.camera_alt,
                ),
                const SizedBox(height: 12),
                _ContactField(
                  controller: _tiktokCtrl,
                  label: AppLocale.tr('tiktok', locale),
                  icon: Icons.music_note,
                ),
                const SizedBox(height: 12),
                _ContactField(
                  controller: _whatsappCtrl,
                  label: AppLocale.tr('whatsapp', locale),
                  icon: Icons.chat,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                _ContactField(
                  controller: _telegramCtrl,
                  label: AppLocale.tr('telegram', locale),
                  icon: Icons.send,
                ),
                const SizedBox(height: 20),
                _SectionHeader(
                  icon: Icons.email,
                  label: AppLocale.tr('contact_email_section', locale),
                ),
                const SizedBox(height: 12),
                _ContactField(
                  controller: _emailCtrl,
                  label: AppLocale.tr('contact_email', locale),
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    if (!emailRegex.hasMatch(value.trim())) {
                      return AppLocale.tr('invalid_email', locale);
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 28),
                ElevatedButton.icon(
                  onPressed: isSaving ? null : _onSave,
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(AppLocale.tr('save', locale)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        Expanded(child: Divider(thickness: 1)),
      ],
    );
  }
}

class _ContactField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const _ContactField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}
