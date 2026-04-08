// Mirrors app-services.js constants exactly

const Map<String, Map<String, double>> stateRates = {
  'Andhra Pradesh': {'homeRate': 7.0, 'publicRate': 12.0},
  'Assam': {'homeRate': 6.5, 'publicRate': 11.0},
  'Bihar': {'homeRate': 6.0, 'publicRate': 10.5},
  'Delhi': {'homeRate': 5.0, 'publicRate': 14.0},
  'Goa': {'homeRate': 4.5, 'publicRate': 11.0},
  'Gujarat': {'homeRate': 5.5, 'publicRate': 12.0},
  'Haryana': {'homeRate': 6.0, 'publicRate': 13.0},
  'Karnataka': {'homeRate': 6.5, 'publicRate': 13.0},
  'Kerala': {'homeRate': 7.5, 'publicRate': 12.0},
  'Madhya Pradesh': {'homeRate': 6.0, 'publicRate': 11.5},
  'Maharashtra': {'homeRate': 8.0, 'publicRate': 14.0},
  'Punjab': {'homeRate': 6.0, 'publicRate': 11.5},
  'Rajasthan': {'homeRate': 7.0, 'publicRate': 12.5},
  'Tamil Nadu': {'homeRate': 6.5, 'publicRate': 12.0},
  'Telangana': {'homeRate': 7.0, 'publicRate': 13.0},
  'Uttar Pradesh': {'homeRate': 6.0, 'publicRate': 11.0},
  'West Bengal': {'homeRate': 6.5, 'publicRate': 11.5},
};

const List<Map<String, dynamic>> vehiclePresets = [
  {'name': 'Tata Nexon EV Max', 'type': 'EV SUV', 'batteryCapacity': 40.5, 'efficiencyKmPerKwh': 8.5, 'fullRangeKm': 437, 'connectorType': 'CCS2'},
  {'name': 'Tata Nexon EV', 'type': 'EV SUV', 'batteryCapacity': 30.2, 'efficiencyKmPerKwh': 8.0, 'fullRangeKm': 312, 'connectorType': 'CCS2'},
  {'name': 'MG ZS EV', 'type': 'EV SUV', 'batteryCapacity': 50.3, 'efficiencyKmPerKwh': 7.5, 'fullRangeKm': 461, 'connectorType': 'CCS2'},
  {'name': 'Hyundai Kona Electric', 'type': 'EV SUV', 'batteryCapacity': 39.2, 'efficiencyKmPerKwh': 8.2, 'fullRangeKm': 452, 'connectorType': 'CCS2'},
  {'name': 'Tata Tiago EV', 'type': 'EV Hatchback', 'batteryCapacity': 24.0, 'efficiencyKmPerKwh': 9.0, 'fullRangeKm': 315, 'connectorType': 'CCS2'},
  {'name': 'Mahindra XUV400', 'type': 'EV SUV', 'batteryCapacity': 39.4, 'efficiencyKmPerKwh': 7.8, 'fullRangeKm': 456, 'connectorType': 'CCS2'},
  {'name': 'BYD Atto 3', 'type': 'EV SUV', 'batteryCapacity': 60.5, 'efficiencyKmPerKwh': 7.0, 'fullRangeKm': 521, 'connectorType': 'CCS2'},
  {'name': 'Ather 450X', 'type': 'EV Scooter', 'batteryCapacity': 3.7, 'efficiencyKmPerKwh': 32.0, 'fullRangeKm': 118, 'connectorType': 'Ather'},
  {'name': 'Ola S1 Pro', 'type': 'EV Scooter', 'batteryCapacity': 3.97, 'efficiencyKmPerKwh': 38.0, 'fullRangeKm': 151, 'connectorType': 'Portable'},
  {'name': 'TVS iQube', 'type': 'EV Scooter', 'batteryCapacity': 3.4, 'efficiencyKmPerKwh': 30.0, 'fullRangeKm': 100, 'connectorType': 'Portable'},
];

const List<Map<String, dynamic>> chargingStations = [
  {'id': 'st_001', 'name': 'Tata Power EZ Charge - Kochi Marine', 'city': 'Kochi', 'state': 'Kerala', 'lat': 9.9312, 'lng': 76.2673, 'stationType': 'Fast Charger', 'pricePerUnit': 12, 'isBatterySwapAvailable': false},
  {'id': 'st_002', 'name': 'KSEB EV Hub - Trivandrum', 'city': 'Trivandrum', 'state': 'Kerala', 'lat': 8.5241, 'lng': 76.9366, 'stationType': 'Fast Charger', 'pricePerUnit': 11, 'isBatterySwapAvailable': false},
  {'id': 'st_003', 'name': 'Ather Grid - Koramangala', 'city': 'Bengaluru', 'state': 'Karnataka', 'lat': 12.9352, 'lng': 77.6245, 'stationType': 'Fast Charger', 'pricePerUnit': 0, 'isBatterySwapAvailable': true},
  {'id': 'st_004', 'name': 'BESCOM EV Station - Indiranagar', 'city': 'Bengaluru', 'state': 'Karnataka', 'lat': 12.9784, 'lng': 77.6408, 'stationType': 'Standard Charger', 'pricePerUnit': 13, 'isBatterySwapAvailable': false},
  {'id': 'st_005', 'name': 'BPCL EV Hub - Connaught Place', 'city': 'Delhi', 'state': 'Delhi', 'lat': 28.6315, 'lng': 77.2167, 'stationType': 'Fast Charger', 'pricePerUnit': 14, 'isBatterySwapAvailable': false},
  {'id': 'st_006', 'name': 'Ather Grid - Powai', 'city': 'Mumbai', 'state': 'Maharashtra', 'lat': 19.1176, 'lng': 72.9060, 'stationType': 'Fast Charger', 'pricePerUnit': 0, 'isBatterySwapAvailable': true},
  {'id': 'st_007', 'name': 'Tata Power - OMR', 'city': 'Chennai', 'state': 'Tamil Nadu', 'lat': 12.9165, 'lng': 80.2275, 'stationType': 'Fast Charger', 'pricePerUnit': 12, 'isBatterySwapAvailable': false},
  {'id': 'st_008', 'name': 'Kazam EV - Hyderabad HITEC', 'city': 'Hyderabad', 'state': 'Telangana', 'lat': 17.4474, 'lng': 78.3762, 'stationType': 'Fast Charger', 'pricePerUnit': 13, 'isBatterySwapAvailable': false},
  {'id': 'st_009', 'name': 'HPCL EV Point - Pune', 'city': 'Pune', 'state': 'Maharashtra', 'lat': 18.5204, 'lng': 73.8567, 'stationType': 'Fast Charger', 'pricePerUnit': 13, 'isBatterySwapAvailable': false},
  {'id': 'st_010', 'name': 'ChargeZone - Ahmedabad SG', 'city': 'Ahmedabad', 'state': 'Gujarat', 'lat': 23.0225, 'lng': 72.5714, 'stationType': 'Fast Charger', 'pricePerUnit': 12, 'isBatterySwapAvailable': false},
];

const List<Map<String, dynamic>> metroCities = [
  {'id': 'kochi', 'cityName': 'Kochi', 'state': 'Kerala', 'lat': 9.9312, 'lng': 76.2673},
  {'id': 'trivandrum', 'cityName': 'Trivandrum', 'state': 'Kerala', 'lat': 8.5241, 'lng': 76.9366},
  {'id': 'bengaluru', 'cityName': 'Bengaluru', 'state': 'Karnataka', 'lat': 12.9716, 'lng': 77.5946},
  {'id': 'chennai', 'cityName': 'Chennai', 'state': 'Tamil Nadu', 'lat': 13.0827, 'lng': 80.2707},
  {'id': 'mumbai', 'cityName': 'Mumbai', 'state': 'Maharashtra', 'lat': 19.0760, 'lng': 72.8777},
  {'id': 'delhi', 'cityName': 'Delhi', 'state': 'Delhi', 'lat': 28.6139, 'lng': 77.2090},
  {'id': 'hyderabad', 'cityName': 'Hyderabad', 'state': 'Telangana', 'lat': 17.3850, 'lng': 78.4867},
  {'id': 'kolkata', 'cityName': 'Kolkata', 'state': 'West Bengal', 'lat': 22.5726, 'lng': 88.3639},
  {'id': 'pune', 'cityName': 'Pune', 'state': 'Maharashtra', 'lat': 18.5204, 'lng': 73.8567},
  {'id': 'ahmedabad', 'cityName': 'Ahmedabad', 'state': 'Gujarat', 'lat': 23.0225, 'lng': 72.5714},
  {'id': 'jaipur', 'cityName': 'Jaipur', 'state': 'Rajasthan', 'lat': 26.9124, 'lng': 75.7873},
  {'id': 'lucknow', 'cityName': 'Lucknow', 'state': 'Uttar Pradesh', 'lat': 26.8467, 'lng': 80.9462},
];
