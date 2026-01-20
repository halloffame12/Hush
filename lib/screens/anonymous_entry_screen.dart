import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hush/navigation/app_router.dart';
import 'package:uuid/uuid.dart';

class AnonymousEntryScreen extends StatefulWidget {
  const AnonymousEntryScreen({super.key});

  @override
  State<AnonymousEntryScreen> createState() => _AnonymousEntryScreenState();
}

class _AnonymousEntryScreenState extends State<AnonymousEntryScreen> {
  final TextEditingController _aliasController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _aliasController.dispose();
    super.dispose();
  }

  void _generateAlias() {
    setState(() {
      _aliasController.text = 'User_${const Uuid().v4().substring(0, 8)}';
    });
  }

  void _enter() {
    final alias = _aliasController.text.trim();
    if (alias.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter or generate an alias')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Simulate brief network call
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.go(Routes.lobby);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final padding = isMobile ? 24.0 : 40.0;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 48),
                // Logo
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6E6E73),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      '🕊️',
                      style: TextStyle(fontSize: 48),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Title
                const Text(
                  'Welcome to HUSH',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFEDEDED),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Subtitle
                const Text(
                  'Anonymous, real-time conversation',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9A9A9C),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // Alias input
                TextField(
                  controller: _aliasController,
                  decoration: InputDecoration(
                    labelText: 'Your Temporary Alias',
                    hintText: 'e.g., Echo_12ab',
                    prefixIcon: const Icon(Icons.person),
                    suffixIcon: _aliasController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () =>
                                _aliasController.clear(),
                          ),
                  ),
                  maxLines: 1,
                  maxLength: 30,
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
                const SizedBox(height: 16),

                // Info text
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F1F22),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '💡 Your alias is temporary and visible only in this session. Nothing is saved.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9A9A9C),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 32),

                // Buttons
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Enter button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _enter,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF0B0B0C),
                                ),
                              ),
                            )
                          : const Text('Enter HUSH'),
                    ),
                    const SizedBox(height: 12),

                    // Generate alias button
                    TextButton.icon(
                      onPressed: _isLoading ? null : _generateAlias,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Generate Random'),
                    ),
                  ],
                ),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
