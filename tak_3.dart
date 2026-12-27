abstract class Insurable {
  double calculateInsuranceCost(int days);
}

abstract class Vehicle {
  final String id;
  final String brand;
  final String model;
  final double dailyRate;
  bool _isRented = false;

  Vehicle(this.id, this.brand, this.model, this.dailyRate);

  bool get isRented => _isRented;

  double calculateRentalCost(int days);

  void markAsRented() {
    _isRented = true;
  }

  void markAsReturned() {
    _isRented = false;
  }

  void displayInfo() {
    final status = _isRented ? 'Rented' : 'Available';
    print('[$id] $brand $model | Rate: $dailyRate EGP/day | Status: $status');
  }
}

class Car extends Vehicle implements Insurable {
  final int numberOfSeats;

  Car(super.id, super.brand, super.model, super.dailyRate, this.numberOfSeats);

  @override
  double calculateRentalCost(int days) {
    return dailyRate * days;
  }

  @override
  double calculateInsuranceCost(int days) {
    return 100.0 * days;
  }

  @override
  void displayInfo() {
    super.displayInfo();
    print('  Type: Car | Seats: $numberOfSeats');
  }
}

class Motorcycle extends Vehicle implements Insurable {
  final bool hasHelmetIncluded;

  Motorcycle(
    super.id,
    super.brand,
    super.model,
    super.dailyRate,
    this.hasHelmetIncluded,
  );

  @override
  double calculateRentalCost(int days) {
    double baseCost = dailyRate * days;
    if (days >= 5) {
      baseCost *= 0.9;
    }
    return baseCost;
  }

  @override
  double calculateInsuranceCost(int days) {
    return 40.0 * days;
  }

  @override
  void displayInfo() {
    super.displayInfo();
    print('  Type: Motorcycle | Helmet Included: $hasHelmetIncluded');
  }
}

class Truck extends Vehicle implements Insurable {
  final double loadCapacityInTons;

  Truck(
    super.id,
    super.brand,
    super.model,
    super.dailyRate,
    this.loadCapacityInTons,
  );

  @override
  double calculateRentalCost(int days) {
    double loadFee = loadCapacityInTons * 50.0 * days;
    return (dailyRate * days) + loadFee;
  }

  @override
  double calculateInsuranceCost(int days) {
    return 250.0 * days;
  }

  @override
  void displayInfo() {
    super.displayInfo();
    print('  Type: Truck | Load Capacity: $loadCapacityInTons tons');
  }
}

class RentalService {
  final String companyName;
  final Map<String, Vehicle> _vehicles = {};

  RentalService(this.companyName);

  void addVehicle(Vehicle vehicle) {
    if (_vehicles.containsKey(vehicle.id)) {
      print('Error: Vehicle ID ${vehicle.id} already exists.');
      return;
    }
    _vehicles[vehicle.id] = vehicle;
    print('Added ${vehicle.brand} ${vehicle.model} (${vehicle.id}).');
  }

  void rentVehicle(String vehicleId, int days, {bool withInsurance = false}) {
    final vehicle = _vehicles[vehicleId];
    if (vehicle == null) {
      print('Error: Vehicle $vehicleId not found.');
      return;
    }
    if (days <= 0) {
      print('Error: Rental days must be greater than zero.');
      return;
    }
    if (vehicle.isRented) {
      print('Error: ${vehicle.brand} ${vehicle.model} is already rented.');
      return;
    }

    double totalCost = vehicle.calculateRentalCost(days);
    double insuranceCost = 0.0;

    if (withInsurance && vehicle is Insurable) {
      insuranceCost = (vehicle as Insurable).calculateInsuranceCost(days);
      totalCost += insuranceCost;
    }

    vehicle.markAsRented();
    print('Rented ${vehicle.brand} ${vehicle.model} for $days days.');
    if (withInsurance) {
      print('  Insurance Cost: $insuranceCost EGP');
    }
    print('  Total Cost: $totalCost EGP');
  }

  void returnVehicle(String vehicleId) {
    final vehicle = _vehicles[vehicleId];
    if (vehicle == null) {
      print('Error: Vehicle $vehicleId not found.');
      return;
    }
    if (!vehicle.isRented) {
      print(
        'Error: ${vehicle.brand} ${vehicle.model} is not currently rented.',
      );
      return;
    }
    vehicle.markAsReturned();
    print('Returned ${vehicle.brand} ${vehicle.model}. Now available.');
  }

  void displayAllVehicles() {
    print('--- $companyName Fleet ---');
    for (final vehicle in _vehicles.values) {
      vehicle.displayInfo();
    }
  }
}

void main() {
  RentalService service = RentalService('Egypt Go Rentals');

  service.addVehicle(Car('V-01', 'Toyota', 'Corolla', 800.0, 5));
  service.addVehicle(Motorcycle('V-02', 'Yamaha', 'MT-03', 300.0, true));
  service.addVehicle(Truck('V-03', 'Mercedes', 'Actros', 1500.0, 10.0));

  service.rentVehicle('V-01', 3, withInsurance: true);
  service.rentVehicle('V-01', 2);

  service.rentVehicle('V-02', 6, withInsurance: false);
  service.rentVehicle('V-03', 2, withInsurance: true);

  service.displayAllVehicles();

  service.returnVehicle('V-01');
  service.returnVehicle('V-01');
}
