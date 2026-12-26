class VehicleInfo {
  const VehicleInfo({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.regNumber,
    required this.vin,
    required this.fuelType,
    required this.transmission,
    required this.odometerKm,
    required this.sellerName,
    required this.sellerPhone,
    required this.askingPrice,
  });

  final String id;
  final String brand;
  final String model;
  final int year;
  final String regNumber;
  final String vin;
  final String fuelType;
  final String transmission;
  final int odometerKm;
  final String sellerName;
  final String sellerPhone;
  final double askingPrice;
}
