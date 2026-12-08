import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

import '../services/app_translation.dart';
import '../providers/app_provider.dart';
import '../services/log.dart';
import '../services/storage_service.dart';
import '../widgets/app_version_text.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Einstellungen'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: context.tr('Export & Import'),
            icon: Icons.import_export,
          ),
          _SubsectionHeader(
            title: context.tr('Speicherort'),
            icon: Icons.folder_outlined,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Aktueller Ordner:'),
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prettyFolder(
                      prov.exportDirectory,
                      unsetLabel: context.tr('Nicht gesetzt'),
                      internalStorageLabel: context.tr('Interner Speicher'),
                    ),
                    style: const TextStyle(fontSize: 13),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (prov.folderProblem && prov.exportError != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber,
                          color: Colors.orange,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            prov.exportError!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.deepOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.folder_open),
                      label: Text(context.tr('Speicherort wählen')),
                      onPressed: () async {
                        final ok = await prov.chooseExportFolder();
                        if (!context.mounted) return;
                        if (ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.tr('Gespeichert: {path}', {
                                  'path': StorageService.displayPath(
                                    prov.exportDirectory,
                                  ),
                                }),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SubsectionHeader(
            title: context.tr('Export & Import'),
            icon: Icons.import_export,
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload_file, color: Colors.blue),
                  title: Text(context.tr('Jetzt exportieren')),
                  subtitle: Text(
                    context.tr(
                      'Speichert Reisen und optional Einstellungen als JSON',
                    ),
                  ),
                  onTap: () async {
                    if (prov.exportDirectory == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            context.tr('Bitte zuerst Speicherort wählen'),
                          ),
                        ),
                      );
                      return;
                    }
                    try {
                      await prov.exportNow();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr('Exportiert nach {path}', {
                                'path': StorageService.displayPath(
                                  prov.exportDirectory,
                                ),
                              }),
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr('Fehler: {error}', {'error': e}),
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.download_outlined,
                    color: Colors.green,
                  ),
                  title: Text(context.tr('JSON importieren')),
                  subtitle: Text(
                    context.tr('Reisen oder Einstellungen aus JSON-Datei laden'),
                  ),
                  onTap: () async {
                    final result = await FilePicker.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['json'],
                      dialogTitle: context.tr('TravelBalance JSON wählen'),
                    );
                    if (result.isNotEmpty && result.single.path != null) {
                      final path = result.single.path!;
                      final content = await File(path).readAsString();
                      if (!context.mounted) return;
                      final ok = await prov.importFromJson(content);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? context.tr('Import erfolgreich!')
                                : context.tr('Import fehlgeschlagen'),
                          ),
                          backgroundColor: ok ? Colors.green : Colors.red,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SubsectionHeader(
            title: context.tr('Automatischer Export'),
            icon: Icons.sync,
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.sync),
                  title: Text(context.tr('Automatisch exportieren')),
                  subtitle: Text(
                    context.tr(
                      'Änderungen in den ausgewählten Ordner schreiben.',
                    ),
                  ),
                  value: prov.automaticExport,
                  onChanged: prov.setAutomaticExport,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: Text(context.tr('Backups behalten')),
                  subtitle: Text(
                    context.tr('{count} Sicherungen', {
                      'count': prov.backupCount,
                    }),
                  ),
                  trailing: DropdownButton<int>(
                    value: prov.backupCount,
                    items: List.generate(
                      50,
                      (index) => DropdownMenuItem(
                        value: index + 1,
                        child: Text('${index + 1}'),
                      ),
                    ),
                    onChanged: (count) {
                      if (count != null) prov.setBackupCount(count);
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.tune),
                  title: Text(context.tr('Einstellungen zusätzlich speichern')),
                  subtitle: Text(
                    context.tr(
                      'Als separate JSON-Datei exportieren und importieren.',
                    ),
                  ),
                  value: prov.saveSettingsFile,
                  onChanged: prov.setSaveSettingsFile,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(
            title: context.tr('Darstellung'),
            icon: Icons.palette_outlined,
          ),
          Card(
            child: RadioGroup<ThemeMode>(
              groupValue: prov.themeMode,
              onChanged: (mode) {
                if (mode != null) prov.setThemeMode(mode);
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    secondary: Icon(Icons.light_mode_outlined),
                    title: Text(context.tr('Hell')),
                    value: ThemeMode.light,
                  ),
                  RadioListTile<ThemeMode>(
                    secondary: Icon(Icons.dark_mode_outlined),
                    title: Text(context.tr('Dunkel')),
                    value: ThemeMode.dark,
                  ),
                  RadioListTile<ThemeMode>(
                    secondary: Icon(Icons.settings_brightness_outlined),
                    title: Text(context.tr('Wie Systemeinstellung')),
                    value: ThemeMode.system,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: Text(context.tr('Sprache')),
              trailing: DropdownButton<AppLanguage>(
                value: prov.appLanguage,
                items: [
                  DropdownMenuItem(
                    value: AppLanguage.system,
                    child: Text(context.tr('Systemsprache')),
                  ),
                  const DropdownMenuItem(
                    value: AppLanguage.german,
                    child: Text('Deutsch'),
                  ),
                  const DropdownMenuItem(
                    value: AppLanguage.english,
                    child: Text('English'),
                  ),
                  const DropdownMenuItem(
                    value: AppLanguage.french,
                    child: Text('Français'),
                  ),
                  const DropdownMenuItem(
                    value: AppLanguage.spanish,
                    child: Text('Español'),
                  ),
                ],
                onChanged: (language) {
                  if (language != null) prov.setAppLanguage(language);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(
            title: context.tr('Diagnose'),
            icon: Icons.bug_report_outlined,
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.description_outlined),
                  title: Text(context.tr('Log-Dateien schreiben')),
                  subtitle: Text(
                    context.tr(
                      'Protokolle nur speichern, wenn diese Option aktiv ist.',
                    ),
                  ),
                  value: prov.writeLogFiles,
                  onChanged: prov.setWriteLogFiles,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.share, color: Colors.deepPurple),
                  title: Text(context.tr('Log teilen')),
                  subtitle: Text(context.tr('Vorhandene Logdateien teilen')),
                  onTap: () async {
                    try {
                      final shared = await LogService.share();
                      if (!shared && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr('Noch keine Logs vorhanden'),
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr('Fehler beim Teilen: {error}', {
                                'error': e,
                              }),
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(
            title: context.tr('Info'),
            icon: Icons.info_outline,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TravelBalance',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  const AppVersionText(),
                  const SizedBox(height: 4),
                  Text(context.tr('Reisekosten einfach aufteilen.')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubsectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SubsectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8, top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.secondary),
          const SizedBox(width: 6),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

String prettyFolder(
  String? uri, {
  String unsetLabel = 'Nicht gesetzt',
  String internalStorageLabel = 'Interner Speicher',
}) {
  if (uri == null) return unsetLabel;
  if (!uri.startsWith('content://')) return uri; // normaler Dateipfad
  final segs = Uri.parse(uri).pathSegments; // bereits dekodiert
  final i = segs.indexOf('tree');
  final id = (i >= 0 && i + 1 < segs.length) ? segs[i + 1] : uri;
  final parts = id.split(':');
  final volume = parts.first == 'primary'
      ? internalStorageLabel
      : parts.first;
  final path = parts.length > 1 ? parts.sublist(1).join(':') : '';
  return path.isEmpty ? volume : '$volume/$path';
}
