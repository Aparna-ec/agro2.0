import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/ai_state_provider.dart';

class AppLayout extends ConsumerWidget {
  const AppLayout({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAiActive = ref.watch(aiStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agro Guardian'),
        actions: [
          const PulsingMicButton(),
          const SizedBox(width: 16),
        ],
      ),
      body: Stack(
        children: [
          // The main active page
          navigationShell,

          // AI Overlay
          if (isAiActive)
            IgnorePointer(
              ignoring: false, // block interactions when active
              child: Container(
                color: Colors.black.withValues(alpha: 0.7),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 24),
                      Text(
                        'AI Guardian is listening...',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Processing your voice command.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => _onTap(context, index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.monitor_heart), label: 'Monitor'),
          BottomNavigationBarItem(icon: Icon(Icons.camera), label: 'AI Cam'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Agro Book'),
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Agro Mart'),
        ],
      ),
    );
  }

  void _onTap(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class PulsingMicButton extends StatefulWidget {
  const PulsingMicButton({super.key});

  @override
  State<PulsingMicButton> createState() => _PulsingMicButtonState();
}

class _PulsingMicButtonState extends State<PulsingMicButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FloatingActionButton(
        mini: true,
        elevation: 4,
        backgroundColor: Theme.of(context).colorScheme.secondary,
        onPressed: () {
          context.push('/chat');
        },
        child: const Icon(Icons.mic, color: Colors.white),
      ),
    );
  }
}
