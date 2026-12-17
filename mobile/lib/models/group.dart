import 'package:splitup_mobile/models/user.dart';

class Group {
  const Group({
    required this.id,
    required this.name,
    required this.members,
    required this.createdById,
    this.createdAt,
  });

  final String id;
  final String name;
  final List<User> members;
  final String createdById;
  final DateTime? createdAt;

  factory Group.fromJson(Map<String, dynamic> json) {
    final rawId = json['_id'] ?? json['id'];
    final createdBy = json['createdBy'];
    String createdById = '';
    if (createdBy is Map) {
      createdById = (createdBy['_id'] ?? createdBy['id'])?.toString() ?? '';
    } else if (createdBy != null) {
      createdById = createdBy.toString();
    }

    final membersJson = json['members'];
    final members = <User>[];
    if (membersJson is List) {
      for (final m in membersJson) {
        if (m is Map) {
          members.add(User.fromJson(Map<String, dynamic>.from(m)));
        }
      }
    }

    return Group(
      id: rawId?.toString() ?? '',
      name: json['name'] as String? ?? '',
      members: members,
      createdById: createdById,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
