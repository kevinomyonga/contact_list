class Contact {
  Contact({
    required this.name,
    required this.phone,
    required this.email,
    this.id,
    this.imagePath,
  });

  // Extract a Contact from a Map retrieved from the database
  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      imagePath: map['imagePath'] as String?,
    );
  }
  final int? id;
  final String name;
  final String phone;
  final String email;
  // This path points to the locally stored image file.
  final String? imagePath;

  // Convert a Contact into a Map for the database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'imagePath': imagePath,
    };
  }
}
