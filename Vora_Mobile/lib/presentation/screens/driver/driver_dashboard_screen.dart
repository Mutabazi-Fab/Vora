import 'package:flutter/material.dart';

import '../../common_widgets/coming_soon_view.dart';

class DriverDashboardScreen extends StatelessWidget {
  const DriverDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Driver Dashboard')),
      body: const ComingSoonView(
        title: 'Driver Dashboard',
        icon: Icons.dashboard_outlined,
        phaseNote:
            'Earnings analytics, Online/Offline toggle, incoming request '
            'pop-up and verification checklist arrive in Phase 5.',
      ),
    );
  }
}
