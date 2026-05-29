import 'package:equatable/equatable.dart';
import 'package:wheretofind/data/models/contact_info.dart';

abstract class ContactState extends Equatable {
  const ContactState();

  @override
  List<Object?> get props => [];
}

class ContactInitial extends ContactState {}

class ContactLoading extends ContactState {}

class ContactLoaded extends ContactState {
  final ContactInfo? contactInfo;

  const ContactLoaded(this.contactInfo);

  @override
  List<Object?> get props => [contactInfo];
}

class ContactSaving extends ContactState {
  final ContactInfo? contactInfo;

  const ContactSaving(this.contactInfo);

  @override
  List<Object?> get props => [contactInfo];
}

class ContactSaved extends ContactState {
  final ContactInfo contactInfo;

  const ContactSaved(this.contactInfo);

  @override
  List<Object?> get props => [contactInfo];
}

class ContactError extends ContactState {
  final String message;

  const ContactError(this.message);

  @override
  List<Object?> get props => [message];
}
