import 'branch_model.dart';

class UserBranchRole {
  final String id;
  final String branchId;
  final String roleId;
  final BranchModel? branch;
  final RoleDetail? role;

  UserBranchRole({
    required this.id,
    required this.branchId,
    required this.roleId,
    this.branch,
    this.role,
  });

  factory UserBranchRole.fromJson(Map<String, dynamic> json) {
    return UserBranchRole(
      id: json['id'] ?? '',
      branchId: json['branchId'] ?? '',
      roleId: json['roleId'] ?? '',
      branch: json['branch'] != null ? BranchModel.fromJson(json['branch']) : null,
      role: json['role'] != null ? RoleDetail.fromJson(json['role']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'branchId': branchId,
      'roleId': roleId,
      'branch': branch?.toJson(),
      'role': role?.toJson(),
    };
  }
}

class RoleDetail {
  final String id;
  final String name;
  final List<dynamic> permissions;

  RoleDetail({
    required this.id,
    required this.name,
    required this.permissions,
  });

  factory RoleDetail.fromJson(Map<String, dynamic> json) {
    return RoleDetail(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      permissions: json['permissions'] ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'permissions': permissions,
    };
  }
}

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final bool isActive;
  final String? phone;
  final List<UserBranchRole> userBranchRoles;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.isActive,
    this.phone,
    required this.userBranchRoles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    var branchRolesList = json['userBranchRoles'] as List? ?? [];
    List<UserBranchRole> roles = branchRolesList.map((e) => UserBranchRole.fromJson(e)).toList();

    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
      isActive: json['isActive'] ?? true,
      phone: json['phone'],
      userBranchRoles: roles,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'isActive': isActive,
      'phone': phone,
      'userBranchRoles': userBranchRoles.map((e) => e.toJson()).toList(),
    };
  }
}
