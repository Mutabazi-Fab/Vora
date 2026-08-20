import 'package:flutter/material.dart';

import '../../common_widgets/coming_soon_view.dart';

class DocumentUploadScreen extends StatelessWidget {
  const DocumentUploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verification Documents')),
      body: const ComingSoonView(
        title: 'Document Upload',
        icon: Icons.badge_outlined,
        phaseNote:
            'ID, License, Insurance, Registration and Selfie uploads plus '
            'the AI pre-check trigger arrive in Phase 5.',
      ),
    );
  }
}
