class StoreOption {
  const StoreOption({required this.id, required this.name});

  final String id;
  final String name;

  factory StoreOption.fromJson(Map<String, dynamic> json) {
    return StoreOption(id: json['id'] as String, name: json['name'] as String);
  }
}
