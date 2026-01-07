class BusModel {
  final String id;
  final String busName;
  final String route;
  final String status;

  BusModel({
    required this.id,
    required this.busName,
    required this.route,
    required this.status,
  });

  factory BusModel.fromMap(String id, Map<String, dynamic> data) {
    return BusModel(
      id: id,
      busName: data['busName'],
      route: data['route'],
      status: data['status'],
    );
  }
}
