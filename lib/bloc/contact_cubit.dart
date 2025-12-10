import 'package:bloc/bloc.dart';
import 'package:contact_list/bloc/bloc.dart';
import 'package:contact_list/database/database.dart';
import 'package:contact_list/models/models.dart';

class ContactCubit extends Cubit<ContactState> {
  ContactCubit() : super(ContactInitial()) {
    loadContacts();
  }
  final ContactDb _db = ContactDb();

  Future<void> loadContacts() async {
    emit(ContactLoading());
    try {
      final contacts = await _db.getContacts();
      emit(ContactLoaded(contacts));
    } catch (e) {
      emit(ContactError('Failed to load contacts: $e'));
    }
  }

  Future<void> addContact(Contact contact) async {
    try {
      await _db.insertContact(contact);
      // After adding, reload the list to update the UI
      await loadContacts();
    } catch (e) {
      emit(ContactError('Failed to add contact: $e'));
    }
  }

  // Update Contact
  Future<void> updateContact(Contact contact) async {
    try {
      if (contact.id == null) return; // Must have an ID to update
      await _db.updateContact(contact);
      await loadContacts();
    } catch (e) {
      emit(ContactError('Failed to update contact: $e'));
    }
  }

  // Delete Contact
  Future<void> deleteContact(int id) async {
    emit(ContactLoading()); // Optional: show loading while deleting
    try {
      await _db.deleteContact(id);
      // Also need to delete the image file from the device storage here
      await loadContacts();
    } catch (e) {
      emit(ContactError('Failed to delete contact: $e'));
    }
  }
}
