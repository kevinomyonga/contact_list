import 'package:contact_list/models/models.dart'; 
import 'package:contact_list/pages/pages.dart'; 
import 'package:go_router/go_router.dart';

// Route names
const String kHomeRoute = '/';
// Route with path parameter for contact ID
const String kDetailsRoute = '/details/:contactId';
// Route for adding a new contact (or editing an existing one)
const String kAddRoute = '/add';

// The kEditRoute constant is no longer strictly necessary if all editing
// happens by navigating to kAddRoute with extra data.

final GoRouter router = GoRouter(
  routes: [
    // 1. Home Route: Shows the list of contacts
    GoRoute(
      path: kHomeRoute,
      builder: (context, state) => const ContactListPage(),
    ),

    // 2. Details Route: Shows the details of a single contact
    GoRoute(
      path: kDetailsRoute,
      builder: (context, state) {
        // Extract the contact ID from the URL path parameters
        final contactId = int.tryParse(state.pathParameters['contactId'] ?? '');
        return ContactDetailsPage(contactId: contactId);
      },
    ),

    // 3. Add/Edit Route: Used for both adding a new contact and editing an existing one
    GoRoute(
      path: kAddRoute,
      builder: (context, state) {
        // Retrieve the optional 'extra' object.
        // This will be null when adding a new contact.
        // This will contain the Contact object when editing 
        // an existing contact (navigated from ContactDetailsPage).
        final contactToEdit = state.extra as Contact?;

        // Pass the extra data to the AddContactScreen
        return AddContactScreen(contactToEdit: contactToEdit);
      },
    ),
  ],
);
