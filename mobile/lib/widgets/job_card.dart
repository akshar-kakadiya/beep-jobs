import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/job.dart';

/// Polished card displaying a single job posting summary.
class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.isSaved,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final Job job;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  static const List<Color> _avatarColors = [
    Color(0xFF3F46E1),
    Color(0xFF0E9F6E),
    Color(0xFF0284C7),
    Color(0xFF7C3AED),
    Color(0xFFD97706),
    Color(0xFFDB2777),
  ];

  Color _companyColor(String company) {
    final hash = company.codeUnits.fold<int>(0, (acc, c) => acc + c);
    return _avatarColors[hash % _avatarColors.length];
  }

  @override
  Widget build(BuildContext context) {
    final avatarColor = _companyColor(job.company);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: avatarColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      job.companyInitials,
                      style: TextStyle(
                        color: avatarColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.inkPrimary,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          job.company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: ValueKey('bookmark_${job.id}'),
                    tooltip: isSaved ? 'Remove bookmark' : 'Save job',
                    onPressed: onToggleBookmark,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isSaved ? AppTheme.primaryIndigo : AppTheme.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetadataPill(
                    icon: job.isRemote
                        ? Icons.wifi_tethering_rounded
                        : Icons.location_on_outlined,
                    label: job.city.isEmpty ? 'Unspecified' : job.city,
                    foreground: job.isRemote
                        ? AppTheme.emeraldAccent
                        : AppTheme.inkSecondary,
                    background: job.isRemote
                        ? AppTheme.emeraldAccent.withValues(alpha: 0.10)
                        : AppTheme.surfaceBg,
                  ),
                  _ExperienceBadge(job: job),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppTheme.cardBorder),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppTheme.inkMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Posted ${job.formattedPostedDate}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.inkMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '#${job.id}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppTheme.inkMuted,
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

class _ExperienceBadge extends StatelessWidget {
  const _ExperienceBadge({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, IconData icon) = switch (job.experienceTier) {
      ExperienceTier.fresher => (
          AppTheme.emeraldAccent,
          AppTheme.emeraldAccent.withValues(alpha: 0.12),
          Icons.auto_awesome_rounded,
        ),
      ExperienceTier.internship => (
          AppTheme.skyAccent,
          AppTheme.skyAccent.withValues(alpha: 0.12),
          Icons.school_outlined,
        ),
      ExperienceTier.entryLevel => (
          AppTheme.primaryIndigo,
          AppTheme.primaryIndigo.withValues(alpha: 0.10),
          Icons.work_outline_rounded,
        ),
      ExperienceTier.experienced => (
          AppTheme.amberAccent,
          AppTheme.amberAccent.withValues(alpha: 0.12),
          Icons.trending_up_rounded,
        ),
    };

    return _MetadataPill(
      icon: icon,
      label: job.experience,
      foreground: fg,
      background: bg,
    );
  }
}

class _MetadataPill extends StatelessWidget {
  const _MetadataPill({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
