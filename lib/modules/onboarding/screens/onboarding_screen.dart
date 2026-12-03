import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onContinue});
  final VoidCallback onContinue;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final _items = const [
    _OnboardingData(FontAwesomeIcons.rulerCombined, 'Perfect measurements', 'Keep every customer measurement neatly organized and ready whenever you need it.'),
    _OnboardingData(FontAwesomeIcons.scissors, 'Orders made simple', 'Track every stitching order from the first measurement to final delivery.'),
    _OnboardingData(FontAwesomeIcons.wallet, 'Your shop, in control', 'Stay on top of collections, pending payments and daily shop activity.'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = _items[_page];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  const Text('TAILOR WALA', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w900, color: AppColors.deepBrown)),
                  const Spacer(),
                  TextAction(label: _page == 2 ? ' ' : 'Skip', onTap: widget.onContinue),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _items.length,
                  onPageChanged: (value) => setState(() => _page = value),
                  itemBuilder: (_, index) {
                    final data = _items[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 230,
                          width: 230,
                          decoration: BoxDecoration(
                            color: AppColors.sand.withValues(alpha: .55),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              height: 142,
                              width: 142,
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(42)),
                              child: FaIcon(data.icon, size: 58, color: AppColors.brown),
                            ),
                          ),
                        ),
                        const SizedBox(height: 42),
                        Text(data.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, height: 1.2)),
                        const SizedBox(height: 14),
                        Text(data.description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, height: 1.65, color: AppColors.muted)),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_items.length, (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 7,
                  width: _page == index ? 24 : 7,
                  decoration: BoxDecoration(color: _page == index ? AppColors.brown : AppColors.taupe, borderRadius: BorderRadius.circular(10)),
                )),
              ),
              const SizedBox(height: 25),
              AppButton(
                label: _page == 2 ? 'Get started' : 'Continue',
                onPressed: () {
                  if (_page == 2) {
                    widget.onContinue();
                  } else {
                    _controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
                  }
                },
                icon: const FaIcon(FontAwesomeIcons.arrowRight, size: 14, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingData {
  const _OnboardingData(this.icon, this.title, this.description);
  final FaIconData icon;
  final String title;
  final String description;
}
