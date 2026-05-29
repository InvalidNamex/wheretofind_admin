import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheretofind/data/repositories/contact_repository.dart';
import 'package:wheretofind/features/contact/cubit/contact_state.dart';

class ContactCubit extends Cubit<ContactState> {
  final ContactRepository repository;

  ContactCubit({required this.repository}) : super(ContactInitial());

  Future<void> load() async {
    emit(ContactLoading());
    try {
      final contact = await repository.fetch();
      emit(ContactLoaded(contact));
    } catch (e) {
      emit(ContactError(e.toString()));
    }
  }

  Future<void> save({
    int? id,
    String? phoneOne,
    String? phoneTwo,
    String? facebook,
    String? instagram,
    String? tiktok,
    String? whatsapp,
    String? telegram,
    String? email,
  }) async {
    final current = state is ContactLoaded
        ? (state as ContactLoaded).contactInfo
        : state is ContactSaved
            ? (state as ContactSaved).contactInfo
            : null;
    emit(ContactSaving(current));
    try {
      final saved = await repository.upsert(
        id: id,
        phoneOne: phoneOne,
        phoneTwo: phoneTwo,
        facebook: facebook,
        instagram: instagram,
        tiktok: tiktok,
        whatsapp: whatsapp,
        telegram: telegram,
        email: email,
      );
      emit(ContactSaved(saved));
    } catch (e) {
      emit(ContactError(e.toString()));
    }
  }
}
