import '../models/ride.dart';

/// Session-only data for the template. No RPC calls or wallet required.
class DemoRideService {
  DemoRideService({bool examples = false}) {
    if (!examples) return;

    final driverRide = Ride(
      start: 'Paris',
      destination: 'Lyon',
      departure: DateTime.now().subtract(
        const Duration(minutes: 30),
      ),
      seatsRemaining: 1,
      fareWei: parseEth('0.003')!,
      depositWei: parseEth('0.001')!,
      isDriver: true,
    );

    driverRide.bookings['Pierre'] = BookingStatus.reserved;
    driverRide.bookings['Marie'] = BookingStatus.reserved;

    rides.add(driverRide);

    final expiredRide = Ride(
      start: 'Lille',
      destination: 'Rouen',
      departure: DateTime.now().subtract(
        const Duration(hours: 25),
      ),
      seatsRemaining: 2,
      fareWei: parseEth('0.002')!,
      depositWei: parseEth('0.001')!,
    );

    expiredRide.bookings[Ride.me] = BookingStatus.reserved;

    rides.add(expiredRide);
  }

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
    ride.bookings[Ride.me] = BookingStatus.reserved;
    return true;
  }

  bool confirmPresence(Ride ride, String passenger) {
    if (!ride.isDriver) return false;

    if (ride.bookings[passenger] != BookingStatus.reserved) {
      return false;
    }

    if (!ride.hasStarted || ride.hasExpired) return false;

    ride.bookings[passenger] = BookingStatus.present;

    return true;
  }

  bool markNoShow(Ride ride, String passenger) {
    if (!ride.isDriver) return false;

    if (ride.bookings[passenger] != BookingStatus.reserved) {
      return false;
    }

    if (!ride.gracePeriodEnded || ride.hasExpired) return false;

    ride.bookings[passenger] = BookingStatus.noShow;

    return true;
  }

  bool expireBooking(Ride ride) {
    if (ride.isDriver) return false;

    if (ride.bookingStatus != BookingStatus.reserved) {
      return false;
    }

    if (!ride.hasExpired) return false;

    ride.bookings[Ride.me] = BookingStatus.expired;

    return true;
  }
}
