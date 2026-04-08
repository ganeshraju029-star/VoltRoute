import 'dart:math';

class BillingService {
  /// Energy Needed (kWh) = Distance / Efficiency
  static double calculateEnergyNeeded(double distanceKm, double efficiencyKmPerKwh) {
    if (efficiencyKmPerKwh <= 0) return 0;
    return double.parse((distanceKm / efficiencyKmPerKwh).toStringAsFixed(2));
  }

  /// Remaining Range = (Battery% / 100) × Full Range
  static double calculateRemainingRange(double batteryPercent, double fullRangeKm) =>
      double.parse(((batteryPercent / 100) * fullRangeKm).toStringAsFixed(2));

  /// Reachability check
  static bool checkReachability(double batteryPercent, double fullRangeKm, double distanceKm) =>
      calculateRemainingRange(batteryPercent, fullRangeKm) >= distanceKm;

  /// Battery end percent
  static double calculateBatteryEnd(double startPercent, double energyKwh, double capacityKwh) {
    final used = (energyKwh / capacityKwh) * 100;
    return max(0, double.parse((startPercent - used).toStringAsFixed(1)));
  }

  /// Generate bill
  static Map<String, dynamic> generateBill(double energyKwh, double unitRate, {double serviceFee = 10}) {
    final chargingCost = double.parse((energyKwh * unitRate).toStringAsFixed(2));
    final total = double.parse((chargingCost + serviceFee).toStringAsFixed(2));
    final invoice = 'VR-${DateTime.now().year}-${(Random().nextInt(9999)).toString().padLeft(4, '0')}';
    return {
      'energyUsedKwh': energyKwh,
      'unitRate': unitRate,
      'chargingCost': chargingCost,
      'serviceFee': serviceFee,
      'totalAmount': total,
      'invoiceNumber': invoice,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  /// EV vs Fuel comparison
  static Map<String, double> compareFuelCost(double distanceKm, double evCost) {
    final petrolCost = double.parse(((distanceKm / 15) * 105).toStringAsFixed(2));
    final dieselCost = double.parse(((distanceKm / 20) * 92).toStringAsFixed(2));
    return {
      'evCost': evCost,
      'petrolCost': petrolCost,
      'dieselCost': dieselCost,
      'savingsVsPetrol': double.parse((petrolCost - evCost).toStringAsFixed(2)),
      'savingsVsDiesel': double.parse((dieselCost - evCost).toStringAsFixed(2)),
    };
  }

  /// CO2 saved
  static double calculateCO2Saved(double distanceKm) =>
      double.parse((distanceKm * 0.10).toStringAsFixed(1));
}
