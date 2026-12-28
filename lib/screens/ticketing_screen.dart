import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../printer_service.dart';
import '../ticketing.dart';
import 'printer_settings_screen.dart';
import 'screen_widgets.dart';

class TicketingScreen extends StatefulWidget {
  const TicketingScreen({super.key, required this.shift});

  final Shift shift;

  @override
  State<TicketingScreen> createState() => _TicketingScreenState();
}

class _TicketingScreenState extends State<TicketingScreen> {
  final _service = const PrinterService();
  final _tickets = <({Trip trip, DateTime time, int number})>[];
  late final BusRoute _route = widget.shift.route;
  int _from = 0;
  late int _to = _route.defaultDestination;
  Discount _discount = Discount.regular;
  PrinterDevice? _printer;
  int _total = 0;
  bool _issuing = false;

  Future<void> _openPrinters() async {
    final settings = await Navigator.of(context)
        .push<({PrinterDevice? printer})>(
          MaterialPageRoute(
            builder: (_) => PrinterSettingsScreen(
              operatorId: widget.shift.operatorId,
              initialPrinter: _printer,
            ),
          ),
        );
    if (mounted && settings != null) {
      setState(() => _printer = settings.printer);
    }
  }

  Future<void> _issue(Trip trip) async {
    if (_issuing) return;
    final printer = _printer;
    if (printer == null) {
      await _openPrinters();
      return;
    }

    final time = DateTime.now();
    final receipt = _tickets.length + 1;
    setState(() => _issuing = true);
    try {
      await _service.printTicket(printer, widget.shift, trip, receipt, time);
    } catch (error) {
      if (!mounted) return;
      setState(() => _issuing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is PlatformException
                ? error.message ?? 'Could not print the ticket.'
                : 'Could not print the ticket.',
          ),
        ),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _tickets.insert(0, (trip: trip, time: time, number: receipt));
      _total += trip.fare;
      _issuing = false;
    });
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.receipt_long_outlined, color: primary),
        title: const Text('Ticket printed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(trip.label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              '${trip.route.code} · ${kilometers(trip.distance)} · Cash ${pesos(trip.fare)}',
            ),
            const SizedBox(height: 8),
            Text('Sent receipt #$receipt to ${printer.name}.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _fill(Trip trip) => setState(() {
    _from = trip.from;
    _to = trip.to;
    _discount = trip.discount;
  });

  @override
  Widget build(BuildContext context) {
    final trip = Trip(_route, _from, _to, _discount);
    final theme = Theme.of(context);
    final wrongStop = _from == _to;
    return PopScope(
      canPop: !_issuing,
      child: MobileFrame(
        width: 520,
        header: ActionBar(
          bottom: false,
          child: Row(
            children: [
              const BusMark(size: 36),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jeep OS', style: theme.textTheme.titleMedium),
                    Text(
                      '${widget.shift.operatorId} · ${_printer == null ? 'No printer' : 'Printer selected'}',
                      style: labelStyle.copyWith(color: muted),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              Tag('Shift ${pesos(_total)}', positive: true),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Printer settings',
                onPressed: _issuing ? null : _openPrinters,
                icon: const Icon(Icons.settings_outlined),
                style: IconButton.styleFrom(
                  backgroundColor: panel,
                  side: const BorderSide(color: line),
                ),
              ),
            ],
          ),
        ),
        body: ListView(
          padding: pagePadding,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Issue bus ticket',
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                Text(
                  '${pesos(_route.rate)} / km',
                  style: mono.copyWith(color: primary, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ScreenCard(
              borderColor: primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _stopPicker(
                    'Boarding stop',
                    _from,
                    primary,
                    (index) => setState(() => _from = index),
                  ),
                  const SizedBox(height: 10),
                  _stopPicker(
                    'Destination stop',
                    _to,
                    amber,
                    (index) => setState(() => _to = index),
                  ),
                  if (wrongStop) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Choose a different destination.',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ScreenCard(
                    color: primaryTint,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _route.code,
                                style: mono.copyWith(
                                  fontSize: 12,
                                  color: primary,
                                ),
                              ),
                              Text(
                                '${trip.discount.label} fare',
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                trip.formula,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Semantics(
                          liveRegion: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                wrongStop ? '—' : pesos(trip.fare),
                                style: mono.copyWith(
                                  fontSize: 20,
                                  color: primary,
                                ),
                              ),
                              Text(
                                kilometers(trip.distance),
                                style: mono.copyWith(
                                  fontSize: 12,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ScreenCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Passenger discount',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Tag(_discount.label),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _discountRow(Discount.values.take(3)),
                  const SizedBox(height: 8),
                  _discountRow(Discount.values.skip(3)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Quick issue',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  _tickets.isEmpty
                      ? 'Tap a preset to fill'
                      : 'Tap recent to fill',
                  style: labelStyle.copyWith(color: muted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_tickets.isEmpty) ...[
              _recent(
                Trip(_route, 1, _route.stops.length - 1, Discount.student),
              ),
              _recent(Trip(_route, 0, 2, Discount.regular)),
            ] else
              for (final ticket in _tickets.take(10))
                _recent(ticket.trip, number: ticket.number, time: ticket.time),
          ],
        ),
        footer: ActionBar(
          child: FilledButton.icon(
            onPressed: _issuing || wrongStop ? null : () => _issue(trip),
            icon: const Icon(Icons.print_outlined, size: 20),
            label: Text(
              _issuing ? 'Printing…' : 'Print & issue · ${pesos(trip.fare)}',
            ),
          ),
        ),
      ),
    );
  }

  Widget _stopPicker(
    String label,
    int stop,
    Color color,
    ValueChanged<int> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Row(
      children: [
        Icon(Icons.circle, color: color, size: 12),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: labelStyle),
              const SizedBox(height: 6),
              Semantics(
                label: label,
                child: DropdownButtonFormField<int>(
                  key: ValueKey((label, stop)),
                  initialValue: stop,
                  isExpanded: true,
                  items: [
                    for (var index = 0; index < _route.stops.length; index++)
                      DropdownMenuItem(
                        value: index,
                        child: Text(
                          _route.stops[index].label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _issuing ? null : (value) => onChanged(value!),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _discountRow(Iterable<Discount> options) => Row(
    children: [
      for (final discount in options)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: ChoiceChip(
              label: SizedBox(
                width: double.infinity,
                child: Text(discount.label, textAlign: TextAlign.center),
              ),
              labelPadding: EdgeInsets.zero,
              labelStyle: labelStyle,
              selected: _discount == discount,
              showCheckmark: false,
              selectedColor: primaryTint,
              side: BorderSide(color: _discount == discount ? primary : line),
              onSelected: _issuing
                  ? null
                  : (_) => setState(() => _discount = discount),
            ),
          ),
        ),
    ],
  );

  Widget _recent(Trip trip, {int? number, DateTime? time}) {
    final clock = time == null
        ? null
        : MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(time));
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: line, width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _issuing ? null : () => _fill(trip),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.label,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${number == null ? '' : '#$number · '}${kilometers(trip.distance)} · ${trip.discount.label}',
                        style: labelStyle.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      pesos(trip.fare),
                      style: mono.copyWith(color: primary),
                    ),
                    if (clock != null)
                      Text(clock, style: labelStyle.copyWith(color: muted)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
