import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/safe_mate_logo.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onEmergencyAccess,
  });

  final VoidCallback onEmergencyAccess;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const SafeMateLogo(size: 54),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your SafeMate',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'No account needed',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'YOUR PRIVACY',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_outline_rounded, color: AppTheme.purple),
              title: const Text('Stored locally'),
              subtitle: const Text('Places you add are kept on this device.'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined, color: AppTheme.purple),
              title: const Text('Optional location'),
              subtitle: const Text(
                'Used only for distance sorting. SafeMate does not save or share it.',
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'HELP',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.emergency_outlined, color: AppTheme.purple),
              title: const Text('Emergency access'),
              subtitle: const Text('Safety guidance and a 112 call option.'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: onEmergencyAccess,
            ),
          ),
        ],
      ),
    );
  }
}
