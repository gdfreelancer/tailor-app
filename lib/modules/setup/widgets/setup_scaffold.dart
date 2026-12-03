import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';

class SetupScaffold extends StatelessWidget {
  const SetupScaffold({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.child,
    this.bottom,
  });
  final int step;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: () => Navigator.maybePop(context),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: FaIcon(FontAwesomeIcons.arrowLeft, size: 16, color: AppColors.deepBrown),
                          ),
                        ),
                        const Spacer(),
                        Text('STEP $step OF 5', style: const TextStyle(fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w800, color: AppColors.muted)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: step / 5,
                        minHeight: 5,
                        backgroundColor: AppColors.sand,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(height: 25),
                    Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.15, color: AppColors.ink)),
                    const SizedBox(height: 8),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.5)),
                  ],
                ),
              ),
              Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 0, 22, 20), child: child)),
              if (bottom != null) Padding(padding: const EdgeInsets.fromLTRB(22, 10, 22, 22), child: bottom!),
            ],
          ),
        ),
      );
}
