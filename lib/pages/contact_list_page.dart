import 'dart:io';

import 'package:contact_list/bloc/bloc.dart';
import 'package:contact_list/models/models.dart';
import 'package:contact_list/routing/routing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ContactListPage extends StatelessWidget {
  const ContactListPage({super.key});

  // Helper method to show the confirmation dialog
  Future<bool?> _confirmDismiss(BuildContext context, Contact contact) {
    return showDialog<bool?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Contact'),
        content: Text(
          'Are you sure you want to permanently delete ${contact.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(ctx, false), // Return false (do not dismiss)
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true), // Return true (dismiss)
            // style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<ContactCubit, ContactState>(
        builder: (context, state) {
          if (state is ContactLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ContactError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is ContactLoaded) {
            if (state.contacts.isEmpty) {
              return const Center(child: Text('No contacts yet!'));
            }
            return ListView.builder(
              itemCount: state.contacts.length,
              itemBuilder: (context, index) {
                final contact = state.contacts[index];

                // ⭐ START OF DISMISSIBLE WIDGET
                return Dismissible(
                  key: ValueKey(contact.id), // Unique key is required
                  direction: DismissDirection
                      .endToStart, // Only allows swipe from right to left
                  // Background shown while swiping
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),

                  // Confirmation dialog logic
                  confirmDismiss: (direction) =>
                      _confirmDismiss(context, contact),

                  // Action to take after confirmation and dismissal
                  onDismissed: (direction) {
                    // Call the delete function on your Cubit
                    // We can be sure contact.id is not null here as it's from the DB
                    context.read<ContactCubit>().deleteContact(contact.id!);

                    // Optional: Show a Snackbar for immediate feedback
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${contact.name} dismissed')),
                    );
                  },

                  // The actual contact tile content
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage:
                          contact.imagePath != null &&
                              File(contact.imagePath!).existsSync()
                          ? FileImage(File(contact.imagePath!))
                          : null,
                      child: contact.imagePath == null
                          ? Text(contact.name[0].toUpperCase())
                          : null,
                    ),
                    title: Text(contact.name),
                    subtitle: Text(contact.phone),
                    onTap: () {
                      // context.go is generally preferred over context.push for GoRouter
                      context.push('/details/${contact.id}');
                    },
                  ),
                );
                // ⭐ END OF DISMISSIBLE WIDGET
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add contact screen
          context.push(kAddRoute);
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
