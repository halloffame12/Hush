import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  int _onlineCount = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLobbyData();
  }

  Future<void> _loadLobbyData() async {
    // Immediate load - no artificial delay
    setState(() => _isLoading = true);

    // In production, this would fetch from socket provider
    // For now, set default state immediately
    if (mounted) {
      setState(() {
        _onlineCount = 0; // Will update when socket connects
        _isLoading = false;
      });
    }
  }

  void _joinRoom(String roomId) {
    context.push('/chat-room?roomId=$roomId');
  }

  void _findRandom() {
    setState(() => _isLoading = true);

    // Reduced delay for better UX
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => _isLoading = false);
        _joinRoom('random');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HUSH Lobby'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Online count card
                Card(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          'Online Right Now',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF9A9A9C),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.circle,
                              size: 8,
                              color: Color(0xFF6E6E73),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _onlineCount.toString(),
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Action section
                const Text(
                  'Find a Match',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                // Random match button
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _findRandom,
                  icon: _isLoading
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
                      : const Icon(Icons.shuffle),
                  label: Text(_isLoading ? 'Matching...' : 'Find Random User'),
                ),
                const SizedBox(height: 32),

                // Public rooms section
                const Text(
                  'Public Rooms',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                // Room list
                _buildRoomCard(
                  icon: Icons.volume_off,
                  name: 'Quiet',
                  description: 'Peaceful & minimal',
                  onTap: () => _joinRoom('quiet'),
                ),
                _buildRoomCard(
                  icon: Icons.terminal,
                  name: 'Tech',
                  description: 'Discuss technology & code',
                  onTap: () => _joinRoom('tech'),
                ),
                _buildRoomCard(
                  icon: Icons.music_note,
                  name: 'Music',
                  description: 'Share & discover sounds',
                  onTap: () => _joinRoom('music'),
                ),
                _buildRoomCard(
                  icon: Icons.nights_stay,
                  name: 'Night',
                  description: 'Late night thoughts',
                  onTap: () => _joinRoom('night'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoomCard({
    required IconData icon,
    required String name,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF6E6E73)),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward, size: 18),
        onTap: onTap,
      ),
    );
  }
}
