import '../models/ride.dart';

/// Session-only data for the template. No RPC calls or wallet required.
class DemoRideService {
  final rides = [
    Ride(
      start: 'Paris',
      destination: 'Lille',
      departure: DateTime.now().add(const Duration(hours: 2)),
      seatsRemaining: 3,
      fareWei: parseEth('0.003')!,
      depositWei: parseEth('0.001')!,
    ),
    Ride(
      start: 'Créteil',
      destination: 'Paris',
      departure: DateTime.now().add(const Duration(days: 1)),
      seatsRemaining: 1,
      fareWei: parseEth('0.001')!,
      depositWei: parseEth('0.0005')!,
    ),
  ];

  void createRide(Ride ride) {
    rides.add(ride);
    rides.sort((a, b) => a.departure.compareTo(b.departure));
  }

  bool bookSeat(Ride ride) {
    if (!ride.canBook) return false;
    ride.seatsRemaining--;
    ride.reserved = true;
    return true;
  }
}
