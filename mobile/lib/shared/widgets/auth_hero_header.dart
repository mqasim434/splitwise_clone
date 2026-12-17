import 'package:flutter/material.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/shared/widgets/splitup_logo.dart';

class AuthHeroHeader extends StatelessWidget {
  const AuthHeroHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(28, top + 24, 28, 40),
      decoration: const BoxDecoration(
        gradient: AppGradients.authHero,
        borderRadius: AppRadii.authHeroBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SplitUpLogo.mark(height: 44),
          const SizedBox(height: 28),
          Text(
            'Share expenses.\nStay Friends.',
            style: AppTextStyles.heroTitle,
          ),
          const SizedBox(height: 12),
          Text(
            'Track who paid, split fairly and settle up with the fewest payments.',
            style: AppTextStyles.heroSubtitle,
          ),
        ],
      ),
    );
  }
}