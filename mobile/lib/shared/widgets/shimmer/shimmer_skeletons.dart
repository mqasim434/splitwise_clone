import 'package:flutter/material.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/shared/widgets/shimmer/app_shimmer.dart';
import 'package:splitup_mobile/shared/widgets/shimmer/shimmer_bone.dart';

/// Groups list loading skeleton — mirrors [GroupsScreen] rows.
class GroupsListSkeleton extends StatelessWidget {
  const GroupsListSkeleton({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          children: [
            for (var i = 0; i < itemCount; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              const _GroupListItemBone(),
            ],
          ],
        ),
      ),
    );
  }
}

class _GroupListItemBone extends StatelessWidget {
  const _GroupListItemBone();

  @override
  Widget build(BuildContext context) {
    return ShimmerCard(
      child: Row(
        children: [
          const ShimmerBone(width: 44, height: 44, radius: AppRadii.md),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBone(width: 148, height: 16),
                const SizedBox(height: 8),
                const ShimmerBone(width: 88, height: 12),
                const SizedBox(height: 12),
                SizedBox(
                  height: 28,
                  child: Stack(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Positioned(
                          left: i * 18.0,
                          child: const ShimmerBone.circle(size: 28),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const ShimmerBone(width: 20, height: 20, radius: AppRadii.sm),
        ],
      ),
    );
  }
}

/// Group detail loading skeleton — mirrors [GroupDetailScreen] layout.
class GroupDetailSkeleton extends StatelessWidget {
  const GroupDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: ShimmerBone(width: 84, height: 32, radius: AppRadii.md),
          ),
          const SizedBox(height: 16),
          ShimmerCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    ShimmerBone(width: 48, height: 48, radius: AppRadii.md),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerBone(width: 168, height: 20),
                          SizedBox(height: 10),
                          ShimmerBone(width: 96, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    ShimmerBone(width: 112, height: 32, radius: 99),
                    ShimmerBone(width: 98, height: 32, radius: 99),
                    ShimmerBone(width: 86, height: 32, radius: 99),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Expanded(
                      child: ShimmerBone(height: 48, radius: AppRadii.md),
                    ),
                    SizedBox(width: 10),
                    ShimmerBone(width: 52, height: 48, radius: AppRadii.md),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const ShimmerBone(width: 104, height: 16),
          const SizedBox(height: 12),
          for (var i = 0; i < 4; i++)
            ShimmerCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              child: const Row(
                children: [
                  ShimmerBone(width: 42, height: 42, radius: AppRadii.md),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBone(width: 140, height: 14),
                        SizedBox(height: 8),
                        ShimmerBone(width: 108, height: 12),
                      ],
                    ),
                  ),
                  ShimmerBone(width: 52, height: 16),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
