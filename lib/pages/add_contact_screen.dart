import 'dart:io';

import 'package:contact_list/bloc/bloc.dart';
import 'package:contact_list/models/models.dart';
import 'package:contact_list/utilities/utilities.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AddContactScreen extends StatefulWidget {
  // Received via GoRouter.extra

  const AddContactScreen({super.key, this.contactToEdit});
  final Contact? contactToEdit;

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _phone;
  late String _email;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final contact = widget.contactToEdit;
    // Pre-fill fields if editing an existing contact
    _name = contact?.name ?? '';
    _phone = contact?.phone ?? '';
    _email = contact?.email ?? '';
    _imagePath = contact?.imagePath;
  }

  Future<void> _saveContact() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Create a new Contact object
      final newContact = Contact(
        // Use existing ID if editing, otherwise it will be null for a new contact
        id: widget.contactToEdit?.id,
        name: _name,
        phone: _phone,
        email: _email,
        imagePath: _imagePath,
      );

      final cubit = context.read<ContactCubit>();

      if (widget.contactToEdit == null) {
        // ADD NEW CONTACT
        await cubit.addContact(newContact);
      } else {
        // UPDATE EXISTING CONTACT
        await cubit.updateContact(newContact);
      }

      // Go back to the previous screen (Contact List or Contact Details)
      context.pop();
    }
  }

  Future<void> _pickImage() async {
    final path =
        await pickAndSaveImage(); // Your utility function from previous answer
    if (path != null) {
      setState(() {
        _imagePath = path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.contactToEdit != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Contact' : 'Add New Contact'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage:
                      _imagePath != null && File(_imagePath!).existsSync()
                      ? FileImage(File(_imagePath!))
                      : null,
                  child: _imagePath == null
                      ? const Icon(Icons.camera_alt, size: 40)
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a name' : null,
                onSaved: (value) => _name = value!,
              ),
              TextFormField(
                initialValue: _phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a phone number' : null,
                onSaved: (value) => _phone = value!,
              ),
              TextFormField(
                initialValue: _email,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                onSaved: (value) => _email = value!,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveContact,
                child: Text(isEditing ? 'Update Contact' : 'Save Contact'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
