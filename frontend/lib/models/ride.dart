enum BookingStatus {
  none(''),
  reserved('Place réservée'),
  present('Présence confirmée'),
  noShow('Absence déclarée'),
  expired('Réservation expirée');

  const BookingStatus(this.label);

  final String label;
}

class Ride {
  Ride({
    required this.start,
    required this.destination,
    required this.departure,
    required this.seatsRemaining,
    required this.fareWei,
    required this.depositWei,
    this.isDriver = false,
  });

  final String start, destination;
  final DateTime departure;
  final BigInt fareWei, depositWei;
  final bool isDriver;
  int seatsRemaining;
  static const me = 'Moi';

  final Map<String, BookingStatus> bookings = {};

  BookingStatus get bookingStatus =>
      bookings[me] ?? BookingStatus.none;
  bool get canBook =>
      !isDriver &&
      bookingStatus == BookingStatus.none &&      seatsRemaining > 0 &&
      departure.isAfter(DateTime.now());
  BigInt get totalWei => fareWei + depositWei;
    bool get hasStarted =>
      !DateTime.now().isBefore(departure);

  bool get gracePeriodEnded =>
      !DateTime.now().isBefore(
        departure.add(const Duration(minutes: 15)),
      );

  bool get hasExpired =>
      !DateTime.now().isBefore(
        departure.add(const Duration(hours: 24)),
      );
}

// Keep ETH inputs exact down to the last wei.
BigInt? parseEth(String input) {
  final value = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d{1,18})?$').hasMatch(value)) return null;
  final parts = value.split('.');
  return BigInt.parse(
    parts.first + (parts.length == 2 ? parts.last : '').padRight(18, '0'),
  );
}

String eth(BigInt wei) {
  final digits = wei.toString().padLeft(19, '0');
  final split = digits.length - 18;
  final fraction = digits.substring(split).replaceFirst(RegExp(r'0+$'), '');
  return '${digits.substring(0, split)}${fraction.isEmpty ? '' : ',$fraction'} ETH';
}
