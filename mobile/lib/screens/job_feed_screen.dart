import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/job.dart';
import '../state/job_feed_controller.dart';
import '../widgets/city_filter_bar.dart';
import '../widgets/feed_states.dart';
import '../widgets/job_card.dart';
import '../widgets/server_settings_dialog.dart';
import 'job_details_screen.dart';

/// Responsive mobile-first screen for discovering fresher-friendly jobs.
class JobFeedScreen extends StatefulWidget {
  const JobFeedScreen({
    super.key,
    required this.controller,
  });

  final JobFeedController controller;

  @override
  State<JobFeedScreen> createState() => _JobFeedScreenState();
}

class _JobFeedScreenState extends State<JobFeedScreen> {
  late final TextEditingController _searchController;

  JobFeedController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: _controller.searchQuery);
    _controller.addListener(_syncSearchText);
    _controller.loadInitial();
  }

  void _syncSearchText() {
    if (_searchController.text != _controller.searchQuery) {
      _searchController.value = TextEditingValue(
        text: _controller.searchQuery,
        selection: TextSelection.collapsed(
          offset: _controller.searchQuery.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_syncSearchText);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openServerSettings() async {
    final newUrl = await ServerSettingsDialog.show(
      context,
      currentBaseUrl: _controller.baseUrl,
    );
    if (newUrl != null && mounted) {
      await _controller.updateBaseUrl(newUrl);
    }
  }

  void _openJobDetail(Job job) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JobDetailsScreen(
          job: job,
          controller: _controller,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final jobs = _controller.visibleJobs;
        final isInitialLoad = _controller.isLoading && jobs.isEmpty;
        final showFullError =
            _controller.errorMessage != null && jobs.isEmpty && !isInitialLoad;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _HeaderSection(
                  controller: _controller,
                  searchController: _searchController,
                  onOpenSettings: _openServerSettings,
                ),
                if (_controller.isLoading && jobs.isNotEmpty)
                  const LinearProgressIndicator(
                    minHeight: 2.5,
                    color: AppTheme.primaryIndigo,
                  ),
                if (_controller.errorMessage != null && jobs.isNotEmpty)
                  _InlineErrorBanner(
                    message: _controller.errorMessage!,
                    onRetry: _controller.refresh,
                  ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppTheme.primaryIndigo,
                    onRefresh: _controller.refresh,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final maxWidth = constraints.maxWidth;
                        final isTwoColumn = maxWidth >= 720;

                        return CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverToBoxAdapter(
                              child: Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 1040),
                                  child: _SummaryStrip(
                                    visibleCount: jobs.length,
                                    fresherOnly: _controller.fresherOnly,
                                    selectedCity: _controller.selectedCity,
                                    savedOnly: _controller.savedOnly,
                                  ),
                                ),
                              ),
                            ),
                            if (isInitialLoad)
                              SliverToBoxAdapter(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 1040),
                                    child: const FeedLoadingSkeleton(),
                                  ),
                                ),
                              )
                            else if (showFullError)
                              SliverToBoxAdapter(
                                child: FeedErrorState(
                                  message: _controller.errorMessage!,
                                  baseUrl: _controller.baseUrl,
                                  onRetry: _controller.loadInitial,
                                  onConfigureServer: _openServerSettings,
                                ),
                              )
                            else if (jobs.isEmpty)
                              SliverToBoxAdapter(
                                child: FeedEmptyState(
                                  savedOnly: _controller.savedOnly,
                                  hasActiveFilters:
                                      _controller.hasActiveFilters,
                                  onResetFilters: _controller.resetFilters,
                                ),
                              )
                            else if (isTwoColumn)
                              _TwoColumnJobSliver(
                                jobs: jobs,
                                isSaved: _controller.isSaved,
                                onTapJob: _openJobDetail,
                                onToggleBookmark: _controller.toggleBookmark,
                              )
                            else
                              _SingleColumnJobSliver(
                                jobs: jobs,
                                isSaved: _controller.isSaved,
                                onTapJob: _openJobDetail,
                                onToggleBookmark: _controller.toggleBookmark,
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({
    required this.controller,
    required this.searchController,
    required this.onOpenSettings,
  });

  final JobFeedController controller;
  final TextEditingController searchController;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppTheme.cardBorder),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppTheme.primaryIndigo,
                            AppTheme.primaryDeep,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Beep Jobs',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.inkPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.emeraldAccent
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'Fresher Feed',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.emeraldAccent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Text(
                            'Verified entry-level roles & internships',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh jobs',
                      onPressed: controller.refresh,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    IconButton(
                      tooltip: 'API Server Settings',
                      onPressed: onOpenSettings,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: controller.onSearchChanged,
                  onSubmitted: (_) => controller.submitSearch(),
                  decoration: InputDecoration(
                    hintText: 'Search role title (e.g. analyst, intern, developer)',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.inkMuted,
                    ),
                    suffixIcon: controller.searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: controller.clearSearch,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        selected: controller.fresherOnly,
                        showCheckmark: false,
                        avatar: Icon(
                          controller.fresherOnly
                              ? Icons.verified_rounded
                              : Icons.layers_outlined,
                          size: 16,
                          color: controller.fresherOnly
                              ? AppTheme.emeraldAccent
                              : AppTheme.inkSecondary,
                        ),
                        label: Text(
                          controller.fresherOnly
                              ? 'Fresher Only (≤1 yr)'
                              : 'All Experience Levels',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: controller.fresherOnly
                                ? AppTheme.emeraldAccent
                                : AppTheme.inkPrimary,
                          ),
                        ),
                        selectedColor:
                            AppTheme.emeraldAccent.withValues(alpha: 0.12),
                        backgroundColor: AppTheme.surfaceBg,
                        side: BorderSide(
                          color: controller.fresherOnly
                              ? AppTheme.emeraldAccent.withValues(alpha: 0.45)
                              : AppTheme.cardBorder,
                        ),
                        onSelected: controller.setFresherOnly,
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        selected: controller.savedOnly,
                        showCheckmark: false,
                        avatar: Icon(
                          controller.savedOnly
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 16,
                          color: controller.savedOnly
                              ? AppTheme.primaryIndigo
                              : AppTheme.inkSecondary,
                        ),
                        label: Text(
                          'Saved (${controller.savedCount})',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: controller.savedOnly
                                ? AppTheme.primaryIndigo
                                : AppTheme.inkPrimary,
                          ),
                        ),
                        selectedColor:
                            AppTheme.primaryIndigo.withValues(alpha: 0.10),
                        backgroundColor: AppTheme.surfaceBg,
                        side: BorderSide(
                          color: controller.savedOnly
                              ? AppTheme.primaryIndigo.withValues(alpha: 0.45)
                              : AppTheme.cardBorder,
                        ),
                        onSelected: (_) => controller.toggleSavedOnly(),
                      ),
                      if (controller.hasActiveFilters) ...[
                        const SizedBox(width: 6),
                        TextButton.icon(
                          onPressed: controller.resetFilters,
                          icon: const Icon(Icons.restart_alt_rounded, size: 16),
                          label: const Text('Reset'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.inkSecondary,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              CityFilterBar(
                cities: controller.availableCities,
                selectedCity: controller.selectedCity,
                onCitySelected: controller.selectCity,
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({
    required this.visibleCount,
    required this.fresherOnly,
    required this.selectedCity,
    required this.savedOnly,
  });

  final int visibleCount;
  final bool fresherOnly;
  final String? selectedCity;
  final bool savedOnly;

  @override
  Widget build(BuildContext context) {
    final noun = visibleCount == 1 ? 'role' : 'roles';
    final scope = savedOnly
        ? 'saved'
        : fresherOnly
            ? 'fresher-friendly'
            : 'total';
    final cityLabel = selectedCity != null ? ' in $selectedCity' : '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$visibleCount $scope $noun$cityLabel',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.inkPrimary,
              ),
            ),
          ),
          const Text(
            'Newest first',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppTheme.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFEF2F2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 18, color: Colors.redAccent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF991B1B)),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SingleColumnJobSliver extends StatelessWidget {
  const _SingleColumnJobSliver({
    required this.jobs,
    required this.isSaved,
    required this.onTapJob,
    required this.onToggleBookmark,
  });

  final List<Job> jobs;
  final bool Function(String jobId) isSaved;
  final ValueChanged<Job> onTapJob;
  final ValueChanged<String> onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
      sliver: SliverList.separated(
        itemCount: jobs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final job = jobs[index];
          return JobCard(
            job: job,
            isSaved: isSaved(job.id),
            onTap: () => onTapJob(job),
            onToggleBookmark: () => onToggleBookmark(job.id),
          );
        },
      ),
    );
  }
}

class _TwoColumnJobSliver extends StatelessWidget {
  const _TwoColumnJobSliver({
    required this.jobs,
    required this.isSaved,
    required this.onTapJob,
    required this.onToggleBookmark,
  });

  final List<Job> jobs;
  final bool Function(String jobId) isSaved;
  final ValueChanged<Job> onTapJob;
  final ValueChanged<String> onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final rowCount = (jobs.length / 2).ceil();

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
      sliver: SliverList.separated(
        itemCount: rowCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, rowIndex) {
          final left = jobs[rowIndex * 2];
          final rightIndex = rowIndex * 2 + 1;
          final right = rightIndex < jobs.length ? jobs[rightIndex] : null;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1008),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: JobCard(
                      job: left,
                      isSaved: isSaved(left.id),
                      onTap: () => onTapJob(left),
                      onToggleBookmark: () => onToggleBookmark(left.id),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: right != null
                        ? JobCard(
                            job: right,
                            isSaved: isSaved(right.id),
                            onTap: () => onTapJob(right),
                            onToggleBookmark: () => onToggleBookmark(right.id),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
