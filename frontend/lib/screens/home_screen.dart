import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../services/demo_ride_service.dart';
import 'publish_form.dart';
import 'departure.dart';
import '../services/web3_service.dart';
import '../config/blockchain_config.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final service = DemoRideService();
    final web3 = Web3Service();
  bool loading = false;

  Future<void> verifierSepolia() async {
    setState(() => loading = true);

    String message;

    try {
      final bloc = await web3.dernierBloc().timeout(
        const Duration(seconds: 15),
      );

      message = 'Sepolia connecté · Bloc $bloc';

      if (BlockchainConfig.estConfigure) {
        final nombre = await web3.nombreTrajets().timeout(
          const Duration(seconds: 15),
        );

        message += '\nNombre de trajets : $nombre';
      }
    } catch (e) {
      message = 'Erreur lors de la lecture blockchain.';
      debugPrint(e.toString());
    }

    if (!mounted) return;

    setState(() => loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    web3.fermer();
    super.dispose();
  }

  Future<void> book(Ride ride) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Réserver une place ?'),
        content: Text(
          '${ride.start} → ${ride.destination}\nTotal avec caution : ${eth(ride.totalWei)}\n\nSimulation sans transfert de fonds.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    if (!service.bookSeat(ride)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ce trajet n’est plus disponible.')),
      );
    }
    setState(() {});
  }

  void updateBooking(bool success) {
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Réservation mise à jour.' : 'Cette action est impossible.',
        ),
      ),
    );
  }

  Widget buildPassengers(Ride ride) {
    if (ride.bookings.isEmpty) {
      return const Text('Aucun passager pour le moment.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 28),
        const Text('Passagers'),
        for (final booking in ride.bookings.entries)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${booking.key} · ${booking.value.label}'),
                if (booking.value == BookingStatus.reserved && !ride.hasExpired)
                  Wrap(
                    spacing: 10,
                    children: [
                      FilledButton(
                        onPressed: ride.hasStarted
                            ? () => updateBooking(
                                service.confirmPresence(ride, booking.key),
                              )
                            : null,
                        child: const Text('Présent'),
                      ),
                      OutlinedButton(
                        onPressed: ride.gracePeriodEnded
                            ? () => updateBooking(
                                service.markNoShow(ride, booking.key),
                              )
                            : null,
                        child: const Text('Absent'),
                      ),
                    ],
                  ),
                if (booking.value == BookingStatus.reserved && ride.hasExpired)
                  const Text('Délai de déclaration dépassé.'),
              ],
            ),
          ),
      ],
    );
  }

  Widget buildRideCard(Ride ride) {
    return _RideCard(
      ride: ride,
      onBook: () => book(ride),
      details: ride.isDriver
          ? buildPassengers(ride)
          : ride.bookingStatus == BookingStatus.reserved && ride.hasExpired
              ? OutlinedButton(
                  onPressed: () => updateBooking(service.expireBooking(ride)),
                  child: const Text('Faire expirer la réservation'),
                )
              : null,
    );
  }

  Widget buildBookings() {
    final bookings = service.rides.where((ride) {
      return !ride.isDriver && ride.bookingStatus != BookingStatus.none;
    }).toList();

    if (bookings.isEmpty) {
      return const Center(child: Text('Aucune réservation pour le moment.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final ride = bookings[index];
        return buildRideCard(ride);
      },
    );
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Covoiturage'),
        actions: [
          IconButton(
            onPressed: loading ? null : verifierSepolia,
            icon: loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_outlined),
            tooltip: 'Vérifier Sepolia',
          ),
          IconButton(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text(
              'Démo locale',
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ],
        bottom: const TabBar(
          tabs: [
            Tab(icon: Icon(Icons.directions_car_outlined), text: 'Trajets'),
            Tab(icon: Icon(Icons.add_road), text: 'Publier'),
            Tab(icon: Icon(Icons.list_alt), text: 'Réservations'),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Builder(
              builder: (context) => TabBarView(
                children: [
                  ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: service.rides.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final ride = service.rides[index];
                      return buildRideCard(ride);
                    },
                  ),
                  PublishForm(
                    onPublish: (ride) {
                      setState(() => service.createRide(ride));
                      DefaultTabController.of(context).animateTo(0);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Trajet publié en démo.')),
                      );
                    },
                  ),
                  buildBookings(),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _RideCard extends StatelessWidget {
  const _RideCard({
    required this.ride,
    required this.onBook,
    this.details,
  });
  final Ride ride;
  final VoidCallback onBook;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seats = ride.seatsRemaining;
    final status = ride.isDriver
        ? 'Votre trajet'
        : ride.bookingStatus != BookingStatus.none
            ? ride.bookingStatus.label
            : seats == 0
                ? 'Complet'
                : 'Déjà parti';
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${ride.start} → ${ride.destination}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              '${formatDeparture(context, ride.departure)} · $seats place${seats == 1 ? '' : 's'}',
            ),
            const Divider(height: 28),
            Text(
              'Prix : ${eth(ride.fareWei)}   •   Caution : ${eth(ride.depositWei)}',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Total : ${eth(ride.totalWei)}',
                  style: theme.textTheme.titleMedium,
                ),
                if (ride.canBook)
                  FilledButton(
                    onPressed: onBook,
                    child: const Text('Réserver'),
                  )
                else
                  Text(
                    status,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            if (details != null) ...[
              const SizedBox(height: 12),
              details!,
            ],
          ],
        ),
      ),
    );
  }
}
