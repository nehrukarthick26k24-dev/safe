import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';

typedef EmergencyDialer = Future<bool> Function(Uri uri);

class EmergencyInformationScreen extends StatefulWidget {
  const EmergencyInformationScreen({
    super.key,
    this.openDialer,
  });

  final EmergencyDialer? openDialer;

  @override
  State<EmergencyInformationScreen> createState() =>
      _EmergencyInformationScreenState();
}

class _EmergencyInformationScreenState extends State<EmergencyInformationScreen> {
  bool _isLaunching = false;
  String? _callError;

  Future<void> _confirmAndOpenDialer() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Call emergency services?'),
        content: const Text(
          'SafeMate will open your phone dialer with 112. Your phone may ask you to tap Call to place the call. Continue only if you need emergency help.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open dialer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _isLaunching = true;
      _callError = null;
    });
    try {
      final openDialer = widget.openDialer ?? _openPhoneDialer;
      final opened = await openDialer(Uri(scheme: 'tel', path: '112'));
      if (!mounted) return;
      if (!opened) {
        setState(() {
          _callError =
              'Could not open the phone dialer. Use your device’s emergency call option.';
        });
      }
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _callError =
            'The phone dialer is unavailable. Use your device’s emergency call option.';
      });
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _callError =
            'Calling is unavailable in this app build. Use your device’s emergency call option.';
      });
    } finally {
      if (mounted) setState(() => _isLaunching = false);
    }
  }

  Future<bool> _openPhoneDialer(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency information')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppTheme.navy, Color(0xFF43316E), AppTheme.purple],
                    ),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.emergency_rounded,
                        color: AppTheme.softPink,
                        size: 34,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Need urgent help?',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Call 112 where available. If your region uses another emergency number, call the local emergency service.',
                        style: TextStyle(color: Color(0xFFE9E4F6), height: 1.45),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const Key('call-emergency-112'),
                          onPressed: _isLaunching ? null : _confirmAndOpenDialer,
                          icon: _isLaunching
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.call_rounded),
                          label: Text(_isLaunching ? 'Opening dialer…' : 'Call 112'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.softPink,
                            foregroundColor: AppTheme.navy,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      if (_callError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _callError!,
                          style: const TextStyle(
                            color: Color(0xFFFFE6EC),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Safety contacts',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                _InformationTile(
                  icon: Icons.phone_in_talk_outlined,
                  title: 'Emergency services',
                  body:
                      'Use 112 where supported, or your local emergency number. Give the dispatcher your location and follow their instructions.',
                ),
                _InformationTile(
                  icon: Icons.person_pin_circle_outlined,
                  title: 'Someone you trust',
                  body:
                      'Use your phone’s Contacts app to call a trusted person. SafeMate does not store personal phone contacts.',
                ),
                _InformationTile(
                  icon: Icons.local_police_outlined,
                  title: 'Nearby support',
                  body:
                      'Your manually entered police booths, help desks, and other places remain in the Saved and Explore tabs.',
                ),
                const SizedBox(height: 18),
                Text(
                  'If you feel unsafe',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                _GuidanceTile(
                  number: '1',
                  text:
                      'Move toward a staffed, well-lit public place if it is safe to do so.',
                ),
                _GuidanceTile(
                  number: '2',
                  text:
                      'Tell emergency services or a trusted person where you are and what help you need.',
                ),
                _GuidanceTile(
                  number: '3',
                  text:
                      'If you cannot call, ask a nearby person or staff member to contact emergency services.',
                ),
                const SizedBox(height: 12),
                Text(
                  'SafeMate does not dispatch responders, place calls automatically, or share your location.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
          ),
        ),
      ),
    );
  }
}

class _InformationTile extends StatelessWidget {
  const _InformationTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.purple),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuidanceTile extends StatelessWidget {
  const _GuidanceTile({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.softPink,
          foregroundColor: AppTheme.navy,
          child: Text(number, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        title: Text(text),
      ),
    );
  }
}
