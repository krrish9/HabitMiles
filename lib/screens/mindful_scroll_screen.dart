import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/stats_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_container.dart';

class MindfulScrollScreen extends ConsumerStatefulWidget {
  const MindfulScrollScreen({super.key});

  @override
  ConsumerState<MindfulScrollScreen> createState() => _MindfulScrollScreenState();
}

class _MindfulScrollScreenState extends ConsumerState<MindfulScrollScreen> {
  final ScrollController _scrollController = ScrollController();
  double _sessionScrollMeters = 0.0;
  double _lastOffset = 0.0;

  // Curated peaceful contents for the mindful feed
  final List<Map<String, dynamic>> _feedItems = [
    {
      'type': 'welcome',
      'title': 'Welcome to Mindful Scroll',
      'body': 'This is a safe space designed to break the cycle of infinite doom-scrolling. Scroll slowly, breathe, and read each card mindfully.',
      'icon': LucideIcons.leaf,
      'color': AppColors.walkingAccent,
    },
    {
      'type': 'breathe',
      'title': 'Breathe with the Circle',
      'body': 'Sync your breathing with the expanding circle below. Inhale as it grows, exhale as it shrinks.',
    },
    {
      'type': 'quote',
      'text': '“Within you, there is a stillness and a sanctuary to which you can retreat at any time and be yourself.”',
      'author': 'Hermann Hesse',
    },
    {
      'type': 'checkin',
      'question': 'How does your body feel right now?',
      'options': ['Tense', 'Relaxed', 'Tired', 'Energetic'],
    },
    {
      'type': 'info',
      'title': 'The Walking Alternative',
      'body': 'Scrolling for just 10 minutes covers about 250 meters. If you spent that time walking, you would take about 330 steps and burn 15 calories. Consider stretching your legs now!',
      'icon': LucideIcons.footprints,
      'color': AppColors.walkingAccent,
    },
    {
      'type': 'quote',
      'text': '“Almost everything will work again if you unplug it for a few minutes, including you.”',
      'author': 'Anne Lamott',
    },
    {
      'type': 'checkin',
      'question': 'What is your current screen time goal today?',
      'options': ['Under 2h', '2h - 4h', '4h+', 'No Limit'],
    },
    {
      'type': 'end',
      'title': 'End of the Trail',
      'body': 'You have successfully completed this mindful feed. Now might be a perfect time to lock your screen, look up, and take a real-world walk.',
      'icon': LucideIcons.milestone,
      'color': AppColors.primary,
    }
  ];

  // Keep track of selected check-in choices to make it interactive
  final Map<int, String> _selectedAnswers = {};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted) return;
    
    final currentOffset = _scrollController.offset;
    final deltaPixels = (currentOffset - _lastOffset).abs();
    _lastOffset = currentOffset;

    if (deltaPixels > 0) {
      // Calculate DPI based on device pixel ratio
      final double pixelRatio = View.of(context).devicePixelRatio;
      final double dpi = pixelRatio * 160.0;
      
      // Convert pixels to meters: meters = (pixels / dpi) * 0.0254
      final meters = (deltaPixels / dpi) * 0.0254;

      setState(() {
        _sessionScrollMeters += meters;
      });

      // Accumulate this scroll distance directly in native storage using mock function
      ref.read(statsProvider.notifier).mockAddScroll(meters);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            // Scrollable Mindful Feed
            ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(top: 80, bottom: 40, left: 20, right: 20),
              itemCount: _feedItems.length,
              itemBuilder: (context, index) {
                final item = _feedItems[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: _buildFeedWidget(item, index),
                );
              },
            ),

            // Floating Distance Bar
            Positioned(
              top: 10,
              left: 20,
              right: 20,
              child: GlassContainer(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                backgroundColor: AppColors.backgroundCard.withValues(alpha: 0.85),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.scrollAccent.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(LucideIcons.scroll, size: 16, color: AppColors.scrollAccent),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "Live Session Scroll",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    Text(
                      "+${_sessionScrollMeters.toStringAsFixed(1)} m",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.scrollAccent,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedWidget(Map<String, dynamic> item, int index) {
    final type = item['type'];

    switch (type) {
      case 'welcome':
      case 'info':
      case 'end':
        return GlassContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(item['icon'], color: item['color'] ?? Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item['title'],
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item['body'],
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
              ),
            ],
          ),
        );

      case 'breathe':
        return GlassContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                item['title'],
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                item['body'],
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 32),
              
              // Breathing Visualizer Guided Circle
              Center(
                child: Container(
                  width: 130,
                  height: 130,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 18,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: const Text(
                    "Breathe",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                )
                .animate(onPlay: (controller) => controller.repeat(reverse: true))
                .scale(
                  duration: 4.seconds,
                  begin: const Offset(0.85, 0.85),
                  end: const Offset(1.25, 1.25),
                  curve: Curves.easeInOut,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );

      case 'quote':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: AppColors.primary, width: 4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['text'],
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontStyle: FontStyle.italic,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "- ${item['author']}",
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );

      case 'checkin':
        final question = item['question'];
        final List<String> options = item['options'];
        final selected = _selectedAnswers[index];

        return GlassContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                question,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              Column(
                children: options.map((option) {
                  final isSelected = selected == option;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedAnswers[index] = option;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withValues(alpha: 0.12) : AppColors.glassBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.glassBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              option,
                              style: TextStyle(
                                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            if (isSelected)
                              Icon(LucideIcons.checkCircle2, color: AppColors.primary, size: 18),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
