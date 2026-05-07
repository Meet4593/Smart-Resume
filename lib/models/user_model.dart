import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 4)
class UserModel extends HiveObject {
  @HiveField(0)
  String uid;

  @HiveField(1)
  String email;

  @HiveField(2)
  String name;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  bool isLoggedIn;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.createdAt,
    this.isLoggedIn = true,
  });

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    DateTime? createdAt,
    bool? isLoggedIn,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'isLoggedIn': isLoggedIn,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        uid: json['uid'] ?? '',
        email: json['email'] ?? '',
        name: json['name'] ?? '',
        createdAt:
            DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
        isLoggedIn: json['isLoggedIn'] ?? true,
      );
}
