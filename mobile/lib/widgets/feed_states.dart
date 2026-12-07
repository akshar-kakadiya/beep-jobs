import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Skeleton placeholder list displayed while the initial feed is loading.
class FeedLoadingSkeleton extends StatelessWidget {
  const FeedLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, _) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _SkeletonBox(width: 44, height: 44, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SkeletonBox(width: 180, height: 16),
                        const SizedBox(height: 8),
                        _SkeletonBox(width: 110, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _SkeletonBox(width: 84, height: 26, radius: 20),
                  const SizedBox(width: 8),
                  _SkeletonBox(width: 108, height: 26, radius: 20),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    this.radius = 8,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE9EEF6),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Empty state when no jobs match the current search, city, or saved filters.
class FeedEmptyState extends StatelessWidget {
  const FeedEmptyState({
    super.key,
    required this.savedOnly,
    required this.hasActiveFilters,
    required this.onResetFilters,
  });

  final bool savedOnly;
  final bool hasActiveFilters;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.primaryIndigo.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                savedOnly
                    ? Icons.bookmark_border_rounded
                    : Icons.search_off_rounded,
                size: 32,
                color: AppTheme.primaryIndigo,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              savedOnly
                  ? 'No saved jobs match these filters'
                  : 'No matching jobs found',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.inkPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              savedOnly
                  ? 'Bookmark roles you like or switch back to all jobs.'
                  : 'Try another role keyword, pick All Cities, or include experienced roles.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.inkSecondary,
                height: 1.4,
              ),
            ),
            if (hasActiveFilters) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onResetFilters,
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('Reset filters'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryIndigo,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Error state with troubleshooting guidance and retry/server-config actions.
class FeedErrorState extends StatelessWidget {
  const FeedErrorState({
    super.key,
    required this.message,
    required this.baseUrl,
    required this.onRetry,
    required this.onConfigureServer,
  });

  final String message;
  final String baseUrl;
  final VoidCallback onRetry;
  final VoidCallback onConfigureServer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  size: 28,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Could not load jobs',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppTheme.inkSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  baseUrl.isEmpty
                      ? 'Start backend: python -m jobfeed.server\nEndpoint: (not configured)'
                      : 'Start backend: python -m jobfeed.server\nEndpoint: $baseUrl/jobs',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: AppTheme.inkSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: onConfigureServer,
                    child: const Text('Server URL'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Retry'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryIndigo,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
