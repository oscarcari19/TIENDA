import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';

class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 3,
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(
              message!,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Shimmer base ─────────────────────────────────────────────────────

class AppShimmerCard extends StatelessWidget {
  const AppShimmerCard({
    super.key,
    this.height = 100,
    this.width = double.infinity,
    this.borderRadius,
  });

  final double height;
  final double width;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.borderLight,
      highlightColor: Colors.white,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: AppColors.borderLight,
          borderRadius: borderRadius ?? AppRadius.card,
        ),
      ),
    );
  }
}

class AppShimmerList extends StatelessWidget {
  const AppShimmerList({super.key, this.count = 4, this.itemHeight = 80});

  final int count;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: count,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, _) => AppShimmerCard(height: itemHeight),
    );
  }
}

// ── Skeleton para cards de producto (grid 2 columnas) ────────────────

class AppShimmerProductGrid extends StatelessWidget {
  const AppShimmerProductGrid({super.key, this.count = 4});
  final int count;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.78,
      ),
      itemCount: count,
      itemBuilder: (_, _) => Shimmer.fromColors(
        baseColor: AppColors.borderLight,
        highlightColor: Colors.white,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.borderLight,
            borderRadius: AppRadius.card,
          ),
        ),
      ),
    );
  }
}

// ── Skeleton para tiendas (lista horizontal) ─────────────────────────

class AppShimmerStoreRow extends StatelessWidget {
  const AppShimmerStoreRow({super.key, this.count = 3});
  final int count;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, _) => Shimmer.fromColors(
          baseColor: AppColors.borderLight,
          highlightColor: Colors.white,
          child: Container(
            width: 190,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: AppRadius.card,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Skeleton para dashboard KPIs ─────────────────────────────────────

class AppShimmerKpiGrid extends StatelessWidget {
  const AppShimmerKpiGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
        ),
        itemCount: 4,
        itemBuilder: (_, _) => Shimmer.fromColors(
          baseColor: AppColors.borderLight,
          highlightColor: Colors.white,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: AppRadius.card,
            ),
          ),
        ),
      ),
    );
  }
}
