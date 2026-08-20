// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    required this.onSubmitted,
    required this.onOpenSettings,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;
  final ValueChanged<DateTime> onSubmitted;
  final VoidCallback onOpenSettings;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  DateTime? _selectedDate;
  DateTime? _lastPicked;
  final TextEditingController _dateController = TextEditingController();

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).languageCode;
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastPicked ??
          DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _lastPicked = picked;
        _dateController.text = maskedDate(picked, locale);
      });
    }
  }

  void _onManualChanged(String value) {
    final locale = Localizations.localeOf(context).languageCode;
    final parsed = tryParseManualDate(value, locale);
    if (parsed != _selectedDate) {
      setState(() => _selectedDate = parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fg = widget.isDark ? Colors.white : Colors.black;
    final muted = widget.isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      tooltip: l10n.settings,
                      onPressed: widget.onOpenSettings,
                    ),
                    IconButton(
                      icon: Icon(
                        widget.isDark ? Icons.light_mode : Icons.dark_mode,
                      ),
                      tooltip: l10n.toggleTheme,
                      onPressed: widget.onToggleTheme,
                    ),
                  ],
                ),
              ),
              Text(
                l10n.appTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: fg,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.onboardingIntro,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: muted, height: 1.4),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _dateController,
                onChanged: _onManualChanged,
                keyboardType: TextInputType.number,
                inputFormatters: [DateInputFormatter()],
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  labelText: l10n.birthDate,
                  hintText: l10n.dateInputHint,
                  border: const OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.cake_outlined),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(l10n.chooseBirthDate),
                style: OutlinedButton.styleFrom(
                  foregroundColor: fg,
                  side: BorderSide(color: fg),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _selectedDate == null
                    ? null
                    : () => widget.onSubmitted(_selectedDate!),
                child: Text(l10n.seeMyLife),
              ),
            ],
          ),
        ),
      ),
    );
  }
}