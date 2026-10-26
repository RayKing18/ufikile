class Contact {
  final String id;
  final String name;
  final String phoneNumber;
  final String relationship; // e.g. Mom, Partner, Friend, Brother
  final bool isPrimary;

  Contact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.relationship = 'Contact',
    this.isPrimary = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phoneNumber': phoneNumber,
        'relationship': relationship,
        'isPrimary': isPrimary,
      };

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
        id: json['id'] as String,
        name: json['name'] as String,
        phoneNumber: json['phoneNumber'] as String,
        relationship: (json['relationship'] as String?) ?? 'Contact',
        isPrimary: json['isPrimary'] as bool? ?? false,
      );

  Contact copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? relationship,
    bool? isPrimary,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      relationship: relationship ?? this.relationship,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}
