class Contact {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String company;
  final String avatarUrl;
  final String status;
  final DateTime createdAt;
  final String notes;

  Contact({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
    required this.avatarUrl,
    required this.status,
    required this.createdAt,
    this.notes = '',
  });

  Contact copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    String? avatarUrl,
    String? status,
    DateTime? createdAt,
    String? notes,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }
}
