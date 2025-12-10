import 'dart:io';

import 'package:contact_list/bloc/bloc.dart';
import 'package:contact_list/database/database.dart';
import 'package:contact_list/models/models.dart';
import 'package:contact_list/routing/routing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ContactDetailsPage extends StatelessWidget {
  const ContactDetailsPage({required this.contactId, super.key});
  final int? contactId;

  @override
  Widget build(BuildContext context) {
    if (contactId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Contact Error')),
        body: const Center(child: Text('Invalid Contact ID')),
      );
    }

    // We'll use a FutureBuilder to fetch the single contact detail.
    // In a production BLoC app, you might trigger a BLoC event to load
    // details, but a simple FutureBuilder is fine here.
    return FutureBuilder<Contact?>(
      future: ContactDb().getContactById(contactId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
          return const Center(
            child: Text('Contact not found or error loading.'),
          );
        }

        final contact = snapshot.data!;

        return Scaffold(
          appBar: AppBar(
            title: Text(contact.name),
            actions: [
              // ⭐ EDIT Button: Navigate to the Add/Edit screen, passing the existing contact
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  // Navigate to the AddContactScreen (used for editing too)
                  context.push(kAddRoute, extra: contact);
                },
              ),
              // ⭐ DELETE Button
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _confirmDelete(context, contact),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage:
                        contact.imagePath != null &&
                            File(contact.imagePath!).existsSync()
                        ? FileImage(File(contact.imagePath!))
                        : null,
                    child: contact.imagePath == null
                        ? Text(
                            contact.name[0].toUpperCase(),
                            style: const TextStyle(fontSize: 40),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                Text('Phone:', style: Theme.of(context).textTheme.titleSmall),
                Text(
                  contact.phone,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Divider(),
                Text('Email:', style: Theme.of(context).textTheme.titleSmall),
                Text(
                  contact.email,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                // Add more details here
              ],
            ),
          ),
        );
      },
    );
  }

  // ⭐ Delete Confirmation Dialog
  void _confirmDelete(BuildContext context, Contact contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Contact'),
        content: Text('Are you sure you want to delete ${contact.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // 1. Close dialog
              Navigator.pop(ctx);
              // 2. Call delete function from Cubit
              context.read<ContactCubit>().deleteContact(contact.id!).then((_) {
                // 3. Navigate back to the main list after deletion
                context.go(kHomeRoute);
              });
            },
            // style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
