class ReportProgramUnggulanModel {
  final int statusCode;
  final String message;
  final ProgramUnggulanEntry? data;
  final ErrorMessage? error;

  ReportProgramUnggulanModel({
    required this.statusCode,
    required this.message,
    required this.data,
    this.error,
  });

  factory ReportProgramUnggulanModel.fromJson(Map<String, dynamic> json) {
    return ReportProgramUnggulanModel(
      statusCode: json['statusCode'] ?? 500,
      message: json['message'] ?? 'Unknown error',
      data: json['data'] != null
          ? ProgramUnggulanEntry.fromJson(json['data'])
          : null,
      error: json['error'] != null
          ? ErrorMessage.fromJson(json['error'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'message': message,
      'data': data?.toJson(),
      'error': error?.toJson(),
    };
  }
}

class ProgramUnggulanEntry {
  final String idPokja4Bidang4;
  final String uuid;
  final String idUser;
  final String kesehatan;
  final String kelestarianLingkunganHidup;
  final String perencanaanSehat;
  final String? catatan;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Role role;
  final Organization organization;

  ProgramUnggulanEntry({
    required this.idPokja4Bidang4,
    required this.uuid,
    required this.idUser,
    required this.kesehatan,
    required this.kelestarianLingkunganHidup,
    required this.perencanaanSehat,
    this.catatan,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.role,
    required this.organization,
  });

  factory ProgramUnggulanEntry.fromJson(Map<String, dynamic> json) {
    if (json['role'] == null || json['organization'] == null) {
      throw Exception('Missing required fields: role or organization');
    }

    return ProgramUnggulanEntry(
      idPokja4Bidang4: json['id_pokja4_bidang4']?.toString() ?? '',
      uuid: json['uuid']?.toString() ?? '',
      idUser: json['id_user']?.toString() ?? '',
      kesehatan: json['kesehatan']?.toString() ?? '0',
      kelestarianLingkunganHidup:
          json['kelestarian_lingkungan_hidup']?.toString() ?? '0',
      perencanaanSehat: json['perencanaan_sehat']?.toString() ?? '0',
      catatan: json['catatan']?.toString(),
      status: json['status']?.toString() ?? 'Proses',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now(),
      role: Role.fromJson(json['role']),
      organization: Organization.fromJson(json['organization']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_pokja4_bidang4': idPokja4Bidang4,
      'uuid': uuid,
      'id_user': idUser,
      'kesehatan': kesehatan,
      'kelestarian_lingkungan_hidup': kelestarianLingkunganHidup,
      'perencanaan_sehat': perencanaanSehat,
      'catatan': catatan,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'role': role.toJson(),
      'organization': organization.toJson(),
    };
  }
}

class ErrorMessage {
  final String message;

  ErrorMessage({required this.message});

  factory ErrorMessage.fromJson(Map<String, dynamic> json) {
    return ErrorMessage(message: json['message'] ?? 'Unknown error');
  }

  Map<String, dynamic> toJson() {
    return {'message': message};
  }
}

class Role {
  final String id;
  final String uuid;
  final String name;

  Role({required this.id, required this.uuid, required this.name});

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'].toString(),
      uuid: json['uuid'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'uuid': uuid, 'name': name};
  }
}

class Organization {
  final String id;
  final String uuid;
  final String name;

  Organization({required this.id, required this.uuid, required this.name});

  factory Organization.fromJson(Map<String, dynamic> json) {
    return Organization(
      id: json['id'].toString(),
      uuid: json['uuid'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'uuid': uuid, 'name': name};
  }
}
