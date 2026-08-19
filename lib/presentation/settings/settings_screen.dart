// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/utils/date_formatter.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.isDark,
    required this.localeCode,
    required this.birthDate,
    required this.onChangeLocale,
    required this.onChangeBirthDate,
  });

  final bool isDark;
  final String? localeCode;
  final DateTime? birthDate;
  final ValueChanged<String?> onChangeLocale;
  final ValueChanged<DateTime> onChangeBirthDate;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.birthDate ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      widget.onChangeBirthDate(picked);
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildLink(String url, String text, bool isDark) {
    return InkWell(
      onTap: () => _launchUrl(url),
      child: Text(
        text,
        style: TextStyle(
          color: isDark ? const Color(0xFF90CAF9) : const Color(0xFF1565C0),
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fg = widget.isDark ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: widget.isDark ? const Color(0xFF000000) : Colors.white,
        foregroundColor: fg,
        elevation: 0,
        title: Text(l10n.settings),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.cake_outlined),
            title: Text(l10n.birthDate),
            subtitle: widget.birthDate == null
                ? null
                : Text(formatDate(context, widget.birthDate!)),
            trailing: TextButton(
              onPressed: _pickBirthDate,
              child: Text(l10n.change),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              l10n.language,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: widget.isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ),
          RadioGroup<String>(
            groupValue: widget.localeCode ?? 'system',
            onChanged: (value) =>
                widget.onChangeLocale(value == 'system' ? null : value),
            child: Column(
              children: [
                RadioListTile<String>(
                  title: Text(l10n.systemDefault),
                  value: 'system',
                ),
                RadioListTile<String>(
                  title: const Text('Português'),
                  value: 'pt',
                ),
                RadioListTile<String>(
                  title: const Text('English'),
                  value: 'en',
                ),
                RadioListTile<String>(
                  title: const Text('Español'),
                  value: 'es',
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            title: Text(
              l10n.settingsLicense,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settingsLicenseText),
                const SizedBox(height: 8),
                _buildLink(
                  'https://github.com/3duardobn/LifeCalendar',
                  l10n.settingsGithub,
                  widget.isDark,
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            title: Text(
              l10n.settingsContact,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(l10n.settingsContactSub),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLink(
                  'https://edbn.dev',
                  l10n.settingsWebsite,
                  widget.isDark,
                ),
                const SizedBox(height: 8),
                _buildLink(
                  'https://github.com/3duardobn/LifeCalendar',
                  l10n.settingsGithub,
                  widget.isDark,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}