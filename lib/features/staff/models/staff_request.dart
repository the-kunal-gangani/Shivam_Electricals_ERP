class StaffRequest {
  const StaffRequest({
    required this.id,
    required this.name,
    this.email,
    this.phone,
  });

  final String id;
  final String name;
  final String? email;
  final String? phone;

  factory StaffRequest.fromJson(Map<String, dynamic> json) {
    return StaffRequest(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
    );
  }
}
