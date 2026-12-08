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
  bool reserved = false;

  bool get canBook =>
      !isDriver &&
      !reserved &&
      seatsRemaining > 0 &&
      departure.isAfter(DateTime.now());
  BigInt get totalWei => fareWei + depositWei;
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
