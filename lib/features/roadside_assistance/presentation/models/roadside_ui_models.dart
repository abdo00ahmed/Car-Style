class RoadsideUiRequest {
  const RoadsideUiRequest({
    required this.id,
    required this.customerName,
    required this.vehicle,
    required this.problem,
    required this.location,
    required this.status,
    required this.price,
    required this.serviceType,
    required this.eta,
    this.workerName,
    this.requestedPrice,
    this.priceChangeReason,
    this.progress = 0,
    this.isComplete = false,
    this.isTowTask = false,
  });

  final String id;
  final String customerName;
  final String vehicle;
  final String problem;
  final String location;
  final String status;
  final String price;
  final String serviceType;
  final String eta;
  final String? workerName;
  final String? requestedPrice;
  final String? priceChangeReason;
  final int progress;
  final bool isComplete;
  final bool isTowTask;
}

class RoadsideUiWorker {
  const RoadsideUiWorker({
    required this.name,
    required this.serviceType,
    required this.distance,
    required this.eta,
    required this.isOnline,
  });

  final String name;
  final String serviceType;
  final String distance;
  final String eta;
  final bool isOnline;
}

class RoadsideDemoData {
  static const requests = [
    RoadsideUiRequest(
      id: '0001',
      customerName: 'Nour Hassan',
      vehicle: 'Toyota Camry 2022',
      problem: "Won't start",
      location: 'Maadi, Cairo',
      status: 'New',
      price: 'EGP 450',
      serviceType: 'Worker',
      eta: '12 min',
    ),
    RoadsideUiRequest(
      id: '0002',
      customerName: 'Omar Adel',
      vehicle: 'Hyundai Elantra 2021',
      problem: 'Flat tire',
      location: 'Nasr City, Cairo',
      status: 'On the way',
      price: 'EGP 600',
      serviceType: 'Winch',
      eta: '8 min',
      workerName: 'Mahmoud Samir',
      requestedPrice: 'EGP 750',
      priceChangeReason: 'A larger tow truck is needed.',
      progress: 2,
      isTowTask: true,
    ),
    RoadsideUiRequest(
      id: '0003',
      customerName: 'Mariam Khaled',
      vehicle: 'Kia Sportage 2020',
      problem: 'Dead battery',
      location: 'Heliopolis, Cairo',
      status: 'Finished',
      price: 'EGP 350',
      serviceType: 'Worker',
      eta: '—',
      workerName: 'Youssef Ali',
      progress: 4,
      isComplete: true,
    ),
  ];

  static const workers = [
    RoadsideUiWorker(
      name: 'Mahmoud Samir',
      serviceType: 'Winch',
      distance: '1.2 km',
      eta: '5 min',
      isOnline: true,
    ),
    RoadsideUiWorker(
      name: 'Youssef Ali',
      serviceType: 'Worker',
      distance: '2.8 km',
      eta: '9 min',
      isOnline: true,
    ),
    RoadsideUiWorker(
      name: 'Karim Mostafa',
      serviceType: 'Tow truck',
      distance: '4.1 km',
      eta: '14 min',
      isOnline: false,
    ),
  ];
}
