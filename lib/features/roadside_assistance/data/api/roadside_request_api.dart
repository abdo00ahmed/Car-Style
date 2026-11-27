import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/roadside_assistance/data/DTO/roadside_request_dto.dart';
import 'package:motory_project/features/roadside_assistance/data/DTO/roadside_response_dto.dart';
import 'package:motory_project/features/roadside_assistance/network/roadside_network.dart';
import 'package:http/http.dart' as http;

@injectable
class RoadsideRequestApi {
  Future<RoadsideNetworkStates<RoadsideResponseDto>> roadsideRequest({
    required String problem,
    required String vehicleType,
    required String notes,
    required String address,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return RoadsideErrorState('You must be signed in to request assistance.');
    }
    final idToken = await user.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      return RoadsideErrorState(
        'Could not authenticate roadside assistance request.',
      );
    }
    final baseUrl = "https://firebase-admin-ntf.runasp.net/";
    final endpoint = "api/roadside/request";
    final url = Uri.parse(baseUrl + endpoint);
    final loaction = await getCurrentLocation(address: address);
    final roadsideRequestDto = RoadsideRequestDto(
      problem: problem,
      location:
          loaction ??
          Location(latitude: 0, longitude: 0, accuracy: 0, address: address),
      vehicleType: vehicleType,
      notes: notes,
    );
    final jsonRequest = roadsideRequestDto.toJson();
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $idToken',
        },
        body: jsonEncode(jsonRequest),
      );
      final body = jsonDecode(response.body);
      switch (response.statusCode) {
        case 201:
          final roadSideDto = RoadsideResponseDto.fromJson(body);
          return RoadsideSuccessState(roadSideDto);
        default:
          return RoadsideErrorState(response.reasonPhrase ?? 'unkown error');
      }
    } catch (e) {
      return RoadsideErrorState(e.toString());
    }
  }

  Future<bool> checkLocationPermission() async {
    bool serviceEnabeld;
    LocationPermission permission;
    serviceEnabeld = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabeld) {
      return false;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }

  Future<Location?> getCurrentLocation({required String address}) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: LocationAccuracy.high),
      );
      final double latitude = position.latitude;
      final double longitude = position.longitude;
      final double accuracy = position.accuracy;
      return Location(
        accuracy: accuracy,
        latitude: latitude,
        longitude: longitude,
        address: address,
      );
    } catch (e) {
      throw Exception('Failed to get current location: $e');
    }
  }
}
