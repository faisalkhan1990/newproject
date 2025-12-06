class Child {
  final String id;
  final String name;
  final String age;
  final String parentId;
  final DateTime dateAdded;
  final String? password; // Password for child login
  final bool isEnabled; // Parent can disable child login

  Child({
    required this.id,
    required this.name,
    required this.age,
    required this.parentId,
    required this.dateAdded,
    this.password,
    this.isEnabled = true,
  });

  Child copyWith({
    String? password,
    bool? isEnabled,
  }) {
    return Child(
      id: id,
      name: name,
      age: age,
      parentId: parentId,
      dateAdded: dateAdded,
      password: password ?? this.password,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'parentId': parentId,
      'dateAdded': dateAdded.toIso8601String(),
      'password': password,
      'isEnabled': isEnabled,
    };
  }

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id'] as String,
      name: json['name'] as String,
      age: json['age'] as String,
      parentId: json['parentId'] as String,
      dateAdded: DateTime.parse(json['dateAdded'] as String),
      password: json['password'] as String?,
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }
}
