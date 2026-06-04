class Deal {
  final String id;
  final String title;
  final String contactName;
  final double value;
  final String stage;
  final DateTime expectedCloseDate;
  final String priority;
  final String description;
  final DateTime createdAt;

  Deal({
    required this.id,
    required this.title,
    required this.contactName,
    required this.value,
    required this.stage,
    required this.expectedCloseDate,
    required this.priority,
    this.description = '',
    required this.createdAt,
  });

  Deal copyWith({
    String? id,
    String? title,
    String? contactName,
    double? value,
    String? stage,
    DateTime? expectedCloseDate,
    String? priority,
    String? description,
    DateTime? createdAt,
  }) {
    return Deal(
      id: id ?? this.id,
      title: title ?? this.title,
      contactName: contactName ?? this.contactName,
      value: value ?? this.value,
      stage: stage ?? this.stage,
      expectedCloseDate: expectedCloseDate ?? this.expectedCloseDate,
      priority: priority ?? this.priority,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
