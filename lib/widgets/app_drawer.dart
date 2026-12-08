import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/app_translation.dart';
import '../providers/app_provider.dart';
import '../screens/event_detail_screen.dart';
import '../screens/add_edit_event_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/event_menu_button.dart';
import '../widgets/app_version_text.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();

    return Drawer(
      child: Column(
        children: [
          // Header
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                ],
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/icon/app_icon.png',
                    width: 64,
                    height: 64,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.travel_explore,
                      size: 64,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TravelBalance',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      context.tr('Reisekosten teilen'),
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // "Meine Reisen" Abschnitt – scrollbar
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Abschnittsheader "Meine Reisen"
                InkWell(
                  onTap: () {
                    Navigator.pop(context); // Drawer schließen
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.luggage,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          context.tr('Meine Reisen'),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, size: 20),
                          tooltip: context.tr('Neue Reise'),
                          color: Theme.of(context).colorScheme.primary,
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddEditEventScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),

                if (prov.events.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      context.tr('Noch keine Reisen'),
                      style: TextStyle(color: Colors.grey[500], fontSize: 13),
                    ),
                  )
                else
                  ...prov.sortedEvents.map(
                    // statt prov.events.map
                    (ev) => ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 14,
                        backgroundColor: Theme.of(context).colorScheme.primary
                            .withValues(alpha: 0.15),
                        child: Text(
                          ev.name[0].toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        ev.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14),
                      ),
                      subtitle: Text(
                        context.tr('{people} Personen · {expenses} Ausgaben', {
                          'people': ev.participants.length,
                          'expenses': ev.expenses.length,
                        }),
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                      trailing: EventMenuButton(
                        event: ev,
                        closeDrawerOnEdit: true,
                        iconSize: 20,
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EventDetailScreen(eventId: ev.id),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // Einstellungen unten verankert
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(context.tr('Einstellungen')),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: AppVersionText(
              showBuild: true,
              prefix: 'TravelBalance v',
              style: TextStyle(color: Colors.grey[400], fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
