import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../services/demo_ride_service.dart';
import 'publish_form.dart';
import 'departure.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final service = DemoRideService();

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

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Covoiturage'),
        actions: [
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
                      return _RideCard(ride: ride, onBook: () => book(ride));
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
  const _RideCard({required this.ride, required this.onBook});
  final Ride ride;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seats = ride.seatsRemaining;
    final status = ride.isDriver
        ? 'Votre trajet'
        : ride.reserved
        ? 'Place réservée'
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
                  FilledButton(onPressed: onBook, child: const Text('Réserver'))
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
          ],
        ),
      ),
    );
  }
}
