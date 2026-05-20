class UserRegistrationModel {
  final String? uid;
  final String name;
  final String email;
  final String phone;
  final String role;
  final bool isActive;

  final String? certificates;
  final String? section;
  final double? rating;

  UserRegistrationModel({
    this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.certificates,
    this.section,
    this.rating,
    required this.isActive,
  });

  factory UserRegistrationModel.fromMap(
      Map<String, dynamic> map,
      String id,
      ) {
    return UserRegistrationModel(
      uid: id,

      name: map['Name']?.toString() ?? "بدون اسم",
      email: map['Email']?.toString() ?? "",
      phone: map['Phone']?.toString() ?? "",
      role: map['Role']?.toString() ?? "Pregnant",

      certificates: map['Certificates']?.toString(),
      section: map['Section']?.toString(),

      // ⭐️ حل مشكلة int/double
      rating: (map['rating'] is int)
          ? (map['rating'] as int).toDouble()
          : map['rating']?.toDouble(),

      // ⭐️ الحسابات القديمة
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'Name': name,
      'Email': email,
      'Phone': phone,
      'Role': role,
      'isActive': isActive,

      if (role == 'Doctor') 'Certificates': certificates,
      if (role == 'Doctor') 'Section': section,
      if (role == 'Doctor') 'rating': rating ?? 0,
    };
  }
}