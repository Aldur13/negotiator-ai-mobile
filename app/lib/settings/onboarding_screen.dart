import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/negotiator_api.dart';
import '../theme.dart';
import 'settings_state.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final TextEditingController _controller;
  bool _testing = false;
  String? _error;
  HealthStatus? _health;

  @override
  void initState() {
    super.initState();
    String defaultUrl = 'http://10.0.2.2:8010';
    try {
      if (!Platform.isAndroid) defaultUrl = 'http://127.0.0.1:8010';
    } catch (_) {
      // Platform unavailable (e.g. web) - keep the emulator default.
    }
    _controller = TextEditingController(text: defaultUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() {
      _testing = true;
      _error = null;
      _health = null;
    });
    try {
      final api = NegotiatorApi(_controller.text.trim());
      final health = await api.health();
      if (!mounted) return;
      setState(() => _health = health);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _continue() async {
    await ref.read(settingsProvider.notifier).setBaseUrl(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'Connect to Negotiator AI',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter the address where your Negotiator AI backend is running. '
                'On the Android emulator, 10.0.2.2 reaches your PC\'s localhost. '
                'On a physical device, use your PC\'s LAN IP.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Backend URL',
                  hintText: 'http://10.0.2.2:8010',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _testing ? null : _testConnection,
                child: _testing
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Test connection'),
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.bad.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.bad.withValues(alpha: 0.4)),
                  ),
                  child: Text(_error!, style: const TextStyle(color: AppColors.bad)),
                ),
              if (_health != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.good.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.good.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.good, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _health!.isClaude
                            ? 'Connected — Claude live'
                            : 'Connected — offline demo mode',
                        style: const TextStyle(color: AppColors.good),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              ElevatedButton(
                onPressed: _health != null ? _continue : null,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
