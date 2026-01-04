class VaultItem {
  final String id;
  final String name;
  final String path;
  final String type; // 'image', 'video', 'file'
  final DateTime createdAt;

  VaultItem({
    required this.id,
    required this.name,
    required this.path,
    required this.type,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory VaultItem.fromJson(Map<String, dynamic> json) {
    return VaultItem(
      id: json['id'],
      name: json['name'],
      path: json['path'],
      type: json['type'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
} 