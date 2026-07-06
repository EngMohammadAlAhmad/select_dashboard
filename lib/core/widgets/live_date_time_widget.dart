import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LiveDateTimeWidget extends StatefulWidget {
  const LiveDateTimeWidget({super.key});

  @override
  State<LiveDateTimeWidget> createState() => _LiveDateTimeWidgetState();
}

class _LiveDateTimeWidgetState extends State<LiveDateTimeWidget> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateText = DateFormat('EEE, MMM d, yyyy').format(_now);
    final timeText = DateFormat('hh:mm:ss a').format(_now);

    return Row(
      mainAxisSize: .min,
      children: [
        _iconText(
          icon: Icons.calendar_today_outlined,
          text: dateText,
          context: context,
        ),
        const SizedBox(width: 16),
        _iconText(
          icon: Icons.access_time_outlined,
          text: timeText,
          context: context,
        ),
      ],
    );
  }

  Widget _iconText({
    required IconData icon,
    required String text,
    required BuildContext context,
  }) {
    return SizedBox(
      width: 140.0,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: .w500,
            ),
          ),
        ],
      ),
    );
  }
}
