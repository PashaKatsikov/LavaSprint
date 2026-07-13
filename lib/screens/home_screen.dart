import 'package:flutter/material.dart';

import '../main.dart';
import '../services/progress_service.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'webview_screen.dart';

const String kPrivacyPolicyUrl = 'https://lavasprinnt.com/privacy-policy.html';
const String kSupportUrl = 'https://lavasprinnt.com/support.html';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  ProgressService? _progress;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute<void>);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  /// Called whenever a route above this one (e.g. the game screen) is
  /// popped and this screen becomes visible again.
  @override
  void didPopNext() => _reload();

  void _reload() {
    ProgressService.load().then((p) {
      if (mounted) setState(() => _progress = p);
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return Scaffold(
      backgroundColor: const Color(0xFF160A07),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/Lava_Sprint_gameplay_assets/bg2_asset.webp',
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black.withValues(alpha: 0.28)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Expanded(
                    child: Center(
                      child: Hero(
                        tag: 'logo',
                        child: Image.asset(
                          'assets/Lava_Sprint_additional_assets/Game_Name.webp',
                          width: 260,
                        ),
                      ),
                    ),
                  ),
                  if (progress != null) _StatsRow(progress: progress),
                  const SizedBox(height: 24),
                  _MenuButton(
                    label: progress != null && progress.currentLevel > 1
                        ? 'Continue — Level ${progress.currentLevel}'
                        : 'Play',
                    icon: Icons.play_arrow_rounded,
                    primary: true,
                    onTap: progress == null
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const GameScreen()),
                            ),
                  ),
                  const SizedBox(height: 12),
                  _MenuButton(
                    label: 'Select Level',
                    icon: Icons.grid_view_rounded,
                    onTap: progress == null
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LevelSelectScreen(progress: progress),
                              ),
                            ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _MenuButton(
                          label: 'Privacy Policy',
                          icon: Icons.privacy_tip_outlined,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const WebViewScreen(
                                title: 'Privacy Policy',
                                url: kPrivacyPolicyUrl,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MenuButton(
                          label: 'Support',
                          icon: Icons.support_agent_outlined,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const WebViewScreen(
                                title: 'Support',
                                url: kSupportUrl,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final ProgressService progress;
  const _StatsRow({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _StatItem(label: 'Score', value: '${progress.totalScore}'),
          _StatItem(label: 'Levels', value: '${progress.levelsCompleted}'),
          _StatItem(label: 'Streak', value: '${progress.currentStreak}'),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFFFC93C),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
        ),
      ],
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback? onTap;

  const _MenuButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: primary
                ? const LinearGradient(colors: [Color(0xFFFFC93C), Color(0xFFFF5A1F)])
                : null,
            color: primary ? null : Colors.black.withValues(alpha: 0.45),
            border: primary ? null : Border.all(color: Colors.white.withValues(alpha: 0.25)),
            boxShadow: primary
                ? [
                    BoxShadow(
                      color: const Color(0xFFFF7A29).withValues(alpha: 0.5),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: primary ? Colors.black : Colors.white, size: 22),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: primary ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
