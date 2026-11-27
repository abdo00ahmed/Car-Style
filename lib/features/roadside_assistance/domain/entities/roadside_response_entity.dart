class RoadsideResponseEntity {
  final String id;
  final String customerUid;
  final String customerName;
  final String customerEmail;
  final String problem;
  final String vehicle;
  final RoadsideResponseLocationEntity? location;
  final String notes;
  final String status;
  final List<RoadsideAssignedWorkerEntity> assignedWorkers;
  final List<String> assignedWorkerUids;
  final String assignedWorkerUid;
  final String assignedWorkerName;
  final RoadsideBillEntity? bill;
  final RoadsideQuoteEntity? quote;
  final RoadsidePriceProposalEntity? priceProposal;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic> additionalProp1;

  const RoadsideResponseEntity({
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
}

class RoadsideResponseLocationEntity {
  final double latitude;
  final double longitude;
  final String address;
  final double accuracy;

  const RoadsideResponseLocationEntity({
    this.latitude = 0,
    this.longitude = 0,
    this.address = '',
    this.accuracy = 0,
  });
}

class RoadsideAssignedWorkerEntity {
  final String workerUid;
  final String workerName;
  final DateTime? assignedAt;

  const RoadsideAssignedWorkerEntity({
    this.workerUid = '',
    this.workerName = '',
    this.assignedAt,
  });
}

class RoadsideBillEntity {
  final String supportType;
  final num amount;
  final String currency;
  final String description;
  final String status;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? decidedAt;

  const RoadsideBillEntity({
    this.supportType = '',
    this.amount = 0,
    this.currency = '',
    this.description = '',
    this.status = '',
    this.createdBy = '',
    this.createdAt,
    this.decidedAt,
  });
}

class RoadsideQuoteEntity {
  final num amount;
  final String currency;
  final String supportType;

  const RoadsideQuoteEntity({
    this.amount = 0,
    this.currency = '',
    this.supportType = '',
  });
}

class RoadsidePriceProposalEntity {
  final Map<String, dynamic> additionalProp1;

  const RoadsidePriceProposalEntity({this.additionalProp1 = const {}});
}
