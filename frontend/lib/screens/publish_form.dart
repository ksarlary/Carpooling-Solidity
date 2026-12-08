import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import 'departure.dart';

class PublishForm extends StatefulWidget {
  const PublishForm({super.key, required this.onPublish});
  final ValueChanged<Ride> onPublish;

  @override
  State<PublishForm> createState() => _PublishFormState();
}

class _PublishFormState extends State<PublishForm> {
  final key = GlobalKey<FormState>();
  late String start, destination;
  late int seats;
  late BigInt fare, deposit;

  Future<void> pickDeparture(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateTime(now.year + 1, now.month, now.day),
      initialDate: field.value ?? now,
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        field.value ?? now.add(const Duration(hours: 1)),
      ),
    );
    if (field.mounted && time != null) {
      field.didChange(
        DateTime(date.year, date.month, date.day, time.hour, time.minute),
      );
      field.validate();
    }
  }

  void publish() {
    final form = key.currentState!;
    if (!form.validate()) return;
    form.save();
    widget.onPublish(
      Ride(
        start: start,
        destination: destination,
        departure: departure,
        seatsRemaining: seats,
        fareWei: fare,
        depositWei: deposit,
        isDriver: true,
      ),
    );
    form.reset();
    FocusScope.of(context).unfocus();
  }

  late DateTime departure;

  Widget amount(String label, {required bool isDeposit}) => TextFormField(
    decoration: InputDecoration(labelText: label, suffixText: 'ETH'),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    validator: (value) {
      final wei = parseEth(value!);
      if (wei == null || wei.bitLength > 256) {
        return 'Montant invalide (18 décimales maximum)';
      }
      if (isDeposit && wei == BigInt.zero) {
        return 'La caution doit être positive';
      }
      return null;
    },
    onSaved: (value) {
      if (isDeposit) {
        deposit = parseEth(value!)!;
      } else {
        fare = parseEth(value!)!;
      }
    },
  );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Form(
      key: key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            'Proposer un trajet',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          for (final label in ['Départ', 'Destination'])
            TextFormField(
              decoration: InputDecoration(labelText: label),
              textCapitalization: TextCapitalization.words,
              validator: (value) =>
                  value!.trim().isEmpty ? 'Champ obligatoire' : null,
              onSaved: (value) {
                if (label == 'Départ') {
                  start = value!.trim();
                } else {
                  destination = value!.trim();
                }
              },
            ),
          FormField<DateTime>(
            validator: (value) =>
                value == null || !value.isAfter(DateTime.now())
                ? 'Choisissez un départ futur'
                : null,
            onSaved: (value) => departure = value!,
            builder: (field) => InkWell(
              onTap: () => pickDeparture(field),
              child: InputDecorator(
                decoration: InputDecoration(
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                  errorText: field.errorText,
                ),
                child: Text(
                  field.value == null
                      ? 'Date et heure'
                      : formatDeparture(context, field.value!),
                ),
              ),
            ),
          ),
          TextFormField(
            initialValue: '1',
            decoration: const InputDecoration(labelText: 'Places disponibles'),
            keyboardType: TextInputType.number,
            validator: (value) => (int.tryParse(value!, radix: 10) ?? 0) < 1
                ? 'Indiquez au moins une place'
                : null,
            onSaved: (value) => seats = int.parse(value!),
          ),
          amount('Prix par place', isDeposit: false),
          amount('Caution par place', isDeposit: true),
          FilledButton.icon(
            onPressed: publish,
            icon: const Icon(Icons.add),
            label: const Text('Publier le trajet'),
          ),
        ],
      ),
    ),
  );
}
