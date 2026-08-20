import 'package:flutter/material.dart';

import '../../common_widgets/coming_soon_view.dart';

class WorkScheduleScreen extends StatelessWidget {
  const WorkScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Work Hours & Schedule')),
      body: const ComingSoonView(
        title: 'Work Schedule',
        icon: Icons.calendar_month_outlined,
        phaseNote:
            'Hourly availability planner per landmark zone arrives in '
            'Phase 5.',
      ),
    );
  }
}
