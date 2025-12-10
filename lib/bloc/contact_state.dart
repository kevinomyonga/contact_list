import 'package:contact_list/models/models.dart';

abstract class ContactState {}

class ContactInitial extends ContactState {}

class ContactLoading extends ContactState {}

class ContactLoaded extends ContactState {
  ContactLoaded(this.contacts);
  final List<Contact> contacts;
}

class ContactError extends ContactState {
  ContactError(this.message);
  final String message;
}
