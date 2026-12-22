import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// App bar title for the attendance steps: the class title, with the session's
/// date and time underneath, so a teacher who leaves and comes back knows which
/// session they are recording.
class SessionAppBarTitle extends StatelessWidget {
  final String title;
  final String? startDate;
  final String? endDate;

  const SessionAppBarTitle({
    super.key,
    required this.title,
    this.startDate,
    this.endDate,
  });

  String? _sessionLabel() {
    final start = DateTime.tryParse(startDate ?? '')?.toLocal();
    if (start == null) return null;
    final end = DateTime.tryParse(endDate ?? '')?.toLocal();

    final day = DateFormat('EEE, MMM d, y').format(start);
    final from = DateFormat('jm').format(start);
    final to = end != null ? ' – ${DateFormat('jm').format(end)}' : '';
    return '$day · $from$to';
  }

  @override
  Widget build(BuildContext context) {
    final label = _sessionLabel();
    if (label == null) return Text(title);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, overflow: TextOverflow.ellipsis),
        Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
