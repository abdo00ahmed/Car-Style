import 'package:motory_project/features/roadside_assistance/domain/entities/roadside_response_entity.dart';

class RoadsideResponseDto {
  final String id;
  final String customerUid;
  final String customerName;
  final String customerEmail;
  final String problem;
  final String vehicle;
  final RoadsideLocationDto? location;
  final String notes;
  final String status;
  final List<RoadsideAssignedWorkerDto> assignedWorkers;
  final List<String> assignedWorkerUids;
  final String assignedWorkerUid;
  final String assignedWorkerName;
  final RoadsideBillDto? bill;
  final RoadsideQuoteDto? quote;
  final RoadsidePriceProposalDto? priceProposal;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic> additionalProp1;

  const RoadsideResponseDto({
    this.id = '',
    this.customerUid = '',
    this.customerName = '',
    this.customerEmail = '',
    this.problem = '',
    this.vehicle = '',
    this.location,
    this.notes = '',
    this.status = '',
    this.assignedWorkers = const [],
    this.assignedWorkerUids = const [],
    this.assignedWorkerUid = '',
    this.assignedWorkerName = '',
    this.bill,
    this.quote,
    this.priceProposal,
    this.createdAt,
    this.updatedAt,
    this.additionalProp1 = const {},
  });

  factory RoadsideResponseDto.fromJson(Map<String, dynamic> json) {
    return RoadsideResponseDto(
      id: json['id']?.toString() ?? '',
      customerUid: json['customerUid']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      customerEmail: json['customerEmail']?.toString() ?? '',
      problem: json['problem']?.toString() ?? '',
      vehicle: json['vehicle']?.toString() ?? '',
      location: json['location'] is Map
          ? RoadsideLocationDto.fromJson(
              Map<String, dynamic>.from(json['location'] as Map),
            )
          : null,
      notes: json['notes']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      assignedWorkers: (json['assignedWorkers'] is List)
          ? (json['assignedWorkers'] as List)
                .whereType<Map>()
                .map(
                  (item) => RoadsideAssignedWorkerDto.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const [],
      assignedWorkerUids: (json['assignedWorkerUids'] is List)
          ? (json['assignedWorkerUids'] as List)
                .map((item) => item?.toString() ?? '')
                .toList()
          : const [],
      assignedWorkerUid: json['assignedWorkerUid']?.toString() ?? '',
      assignedWorkerName: json['assignedWorkerName']?.toString() ?? '',
      bill: json['bill'] is Map
          ? RoadsideBillDto.fromJson(
              Map<String, dynamic>.from(json['bill'] as Map),
            )
          : null,
      quote: json['quote'] is Map
          ? RoadsideQuoteDto.fromJson(
              Map<String, dynamic>.from(json['quote'] as Map),
            )
          : null,
      priceProposal: json['priceProposal'] is Map
          ? RoadsidePriceProposalDto.fromJson(
              Map<String, dynamic>.from(json['priceProposal'] as Map),
            )
          : null,
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
      additionalProp1: json['additionalProp1'] is Map
          ? Map<String, dynamic>.from(json['additionalProp1'] as Map)
          : const {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerUid': customerUid,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'problem': problem,
      'vehicle': vehicle,
      'location': location?.toJson(),
      'notes': notes,
      'status': status,
      'assignedWorkers': assignedWorkers
          .map((worker) => worker.toJson())
          .toList(),
      'assignedWorkerUids': assignedWorkerUids,
      'assignedWorkerUid': assignedWorkerUid,
      'assignedWorkerName': assignedWorkerName,
      'bill': bill?.toJson(),
      'quote': quote?.toJson(),
      'priceProposal': priceProposal?.toJson(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'additionalProp1': additionalProp1,
    };
  }

  RoadsideResponseEntity toEntity() {
    return RoadsideResponseEntity(
      id: id,
      customerUid: customerUid,
      customerName: customerName,
      customerEmail: customerEmail,
      problem: problem,
      vehicle: vehicle,
      location: location?.toEntity(),
      notes: notes,
      status: status,
      assignedWorkers: assignedWorkers
          .map((worker) => worker.toEntity())
          .toList(),
      assignedWorkerUids: List<String>.from(assignedWorkerUids),
      assignedWorkerUid: assignedWorkerUid,
      assignedWorkerName: assignedWorkerName,
      bill: bill?.toEntity(),
      quote: quote?.toEntity(),
      priceProposal: priceProposal?.toEntity(),
      createdAt: createdAt,
      updatedAt: updatedAt,
      additionalProp1: Map<String, dynamic>.from(additionalProp1),
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}

class RoadsideLocationDto {
  final double latitude;
  final double longitude;
  final String address;
  final double accuracy;

  const RoadsideLocationDto({
    this.latitude = 0,
    this.longitude = 0,
    this.address = '',
    this.accuracy = 0,
  });

  factory RoadsideLocationDto.fromJson(Map<String, dynamic> json) {
    return RoadsideLocationDto(
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      address: json['address']?.toString() ?? '',
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'accuracy': accuracy,
    };
  }

  RoadsideResponseLocationEntity toEntity() {
    return RoadsideResponseLocationEntity(
      latitude: latitude,
      longitude: longitude,
      address: address,
      accuracy: accuracy,
    );
  }
}

class RoadsideAssignedWorkerDto {
  final String workerUid;
  final String workerName;
  final DateTime? assignedAt;

  const RoadsideAssignedWorkerDto({
    this.workerUid = '',
    this.workerName = '',
    this.assignedAt,
  });

  factory RoadsideAssignedWorkerDto.fromJson(Map<String, dynamic> json) {
    return RoadsideAssignedWorkerDto(
      workerUid: json['workerUid']?.toString() ?? '',
      workerName: json['workerName']?.toString() ?? '',
      assignedAt: RoadsideResponseDto._parseDateTime(json['assignedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workerUid': workerUid,
      'workerName': workerName,
      'assignedAt': assignedAt?.toIso8601String(),
    };
  }

  RoadsideAssignedWorkerEntity toEntity() {
    return RoadsideAssignedWorkerEntity(
      workerUid: workerUid,
      workerName: workerName,
      assignedAt: assignedAt,
    );
  }
}

class RoadsideBillDto {
  final String supportType;
  final num amount;
  final String currency;
  final String description;
  final String status;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? decidedAt;

  const RoadsideBillDto({
    this.supportType = '',
    this.amount = 0,
    this.currency = '',
    this.description = '',
    this.status = '',
    this.createdBy = '',
    this.createdAt,
    this.decidedAt,
  });

  factory RoadsideBillDto.fromJson(Map<String, dynamic> json) {
    return RoadsideBillDto(
      supportType: json['supportType']?.toString() ?? '',
      amount: json['amount'] is num ? json['amount'] as num : 0,
      currency: json['currency']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      createdBy: json['createdBy']?.toString() ?? '',
      createdAt: RoadsideResponseDto._parseDateTime(json['createdAt']),
      decidedAt: RoadsideResponseDto._parseDateTime(json['decidedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'supportType': supportType,
      'amount': amount,
      'currency': currency,
      'description': description,
      'status': status,
      'createdBy': createdBy,
      'createdAt': createdAt?.toIso8601String(),
      'decidedAt': decidedAt?.toIso8601String(),
    };
  }

  RoadsideBillEntity toEntity() {
    return RoadsideBillEntity(
      supportType: supportType,
      amount: amount,
      currency: currency,
      description: description,
      status: status,
      createdBy: createdBy,
      createdAt: createdAt,
      decidedAt: decidedAt,
    );
  }
}

class RoadsideQuoteDto {
  final num amount;
  final String currency;
  final String supportType;

  const RoadsideQuoteDto({
    this.amount = 0,
    this.currency = '',
    this.supportType = '',
  });

  factory RoadsideQuoteDto.fromJson(Map<String, dynamic> json) {
    return RoadsideQuoteDto(
      amount: json['amount'] is num ? json['amount'] as num : 0,
      currency: json['currency']?.toString() ?? '',
      supportType: json['supportType']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'amount': amount, 'currency': currency, 'supportType': supportType};
  }

  RoadsideQuoteEntity toEntity() {
    return RoadsideQuoteEntity(
      amount: amount,
      currency: currency,
      supportType: supportType,
    );
  }
}

class RoadsidePriceProposalDto {
  final Map<String, dynamic> additionalProp1;

  const RoadsidePriceProposalDto({this.additionalProp1 = const {}});

  factory RoadsidePriceProposalDto.fromJson(Map<String, dynamic> json) {
    return RoadsidePriceProposalDto(
      additionalProp1: json['additionalProp1'] is Map
          ? Map<String, dynamic>.from(json['additionalProp1'] as Map)
          : const {},
    );
  }

  Map<String, dynamic> toJson() {
    return {'additionalProp1': additionalProp1};
  }

  RoadsidePriceProposalEntity toEntity() {
    return RoadsidePriceProposalEntity(
      additionalProp1: Map<String, dynamic>.from(additionalProp1),
    );
  }
}
