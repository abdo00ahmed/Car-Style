import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/data/network/service_network.dart';

@injectable
class ServiceFirestore {
  CollectionReference<ServiceDTO> getCollection() {
    return FirebaseFirestore.instance
        .collection(ServiceDTO.collection)
        .withConverter(
          fromFirestore: (snapshot, _) => ServiceDTO.fromJson(snapshot.data()!),
          toFirestore: (dto, _) => dto.toJson(),
        );
  }

  Future<ServiceNetworkResult<ServiceDTO>> addService(ServiceDTO dto) async {
    try {
      final docRef = getCollection().doc();
      final service = dto.copyWith(id: docRef.id);
      await docRef.set(service);
      return ServiceSuccess<ServiceDTO>(service);
    } on Exception catch (e) {
      return ServiceError<ServiceDTO>(e.toString());
    }
  }

  Future<ServiceNetworkResult<List<ServiceDTO>>> getAllServices() async {
    try {
      final snapshot = await getCollection().get();
      final services = snapshot.docs
          .map((doc) => doc.data().copyWith(id: doc.id))
          .toList();
      return ServiceSuccess<List<ServiceDTO>>(services);
    } on Exception catch (e) {
      return ServiceError<List<ServiceDTO>>(e.toString());
    }
  }

  Future<ServiceNetworkResult<ServiceDTO>> updateService(
    String id,
    ServiceDTO dto,
  ) async {
    try {
      await getCollection().doc(id).update(dto.toJson());
      final updated = await getCollection().doc(id).get();
      return ServiceSuccess<ServiceDTO>(updated.data()!);
    } on Exception catch (e) {
      return ServiceError<ServiceDTO>(e.toString());
    }
  }

  Future<ServiceNetworkResult<ServiceDTO>> deleteService(String id) async {
    try {
      final doc = await getCollection().doc(id).get();
      await getCollection().doc(id).delete();
      return ServiceSuccess<ServiceDTO>(doc.data()!);
    } on Exception catch (e) {
      return ServiceError<ServiceDTO>(e.toString());
    }
  }
}
