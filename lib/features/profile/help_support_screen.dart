import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/disclaimer_banner.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const List<({String q, String a})> _faqs = [
    (
      q: 'What should I inspect first on a used car?',
      a: 'Start with matching RC/VIN/engine numbers and cold-start engine behaviour, then inspect panels for uneven gaps or repainting, tyres for uneven wear, interior moisture/odours, and brakes/suspension during a test drive.',
    ),
    (
      q: 'Why does a missing check lower or hold back my verdict?',
      a: 'BuyRight Auto never treats an uninspected item as passed. Unchecked safety or engine items remain flagged until you actually inspect them.',
    ),
    (
      q: 'Can photos detect all accident or flood damage?',
      a: 'No. Photographs only reveal visible surface cues. Sub-frame bending, internal rust, wiring corrosion, and hidden mechanical wear require a qualified workshop lift inspection.',
    ),
    (
      q: 'Does BuyRight Auto verify RC or insurance with government registries?',
      a: 'Not in offline mode. Always confirm RC, hypothecation, challans, PUC, and insurance validity directly with official portals before paying.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DisclaimerBanner(
            message: AppConstants.officialVerificationUnavailable,
          ),
          const SizedBox(height: 12),
          const DisclaimerBanner(
            message: AppConstants.hiddenDamageDisclaimer,
            icon: Icons.warning_amber_rounded,
          ),
          const SizedBox(height: 18),
          Text(
            'Frequently Asked Questions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          for (final faq in _faqs) ...[
            Card(
              child: ExpansionTile(
                title: Text(
                  faq.q,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [Text(faq.a)],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
