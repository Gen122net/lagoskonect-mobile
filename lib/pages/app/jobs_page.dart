import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/job.dart';
import 'package:lagoskonnect/services/job_service.dart';
import 'package:lagoskonnect/pages/app/job_detail_page.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final _searchController = TextEditingController();
  String _selectedType = 'All Types';

  List<Job> _jobs = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchJobs();
  }

  Future<void> _fetchJobs() async {
    setState(() => _isLoading = true);

    final service = context.read<JobService>();
    final response = await service.fetchJobs();

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      setState(() {
        _jobs = response.data!.data;
        _errorMessage = null;
      });
    } else {
      setState(() =>
          _errorMessage = response.error?.message ?? 'Failed to load jobs');
    }

    setState(() => _isLoading = false);
  }

  List<Job> get _visibleJobs {
    final query = _searchController.text.trim().toLowerCase();
    var jobs = _jobs;
    if (_selectedType != 'All Types') {
      jobs = jobs.where((j) => j.jobType == _selectedType).toList();
    }
    if (query.isNotEmpty) {
      jobs = jobs
          .where((j) =>
              j.title.toLowerCase().contains(query) ||
              j.company.toLowerCase().contains(query))
          .toList();
    }
    return jobs;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jobs = _visibleJobs;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: Text('Jobs', style: AppTextStyles.headlineSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Column(
        children: [
          // Header hero
          _buildHeroCard(),

          const SizedBox(height: 16),

          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
            child: Row(
              children: [
                Text(
                  _isLoading ? 'Loading…' : 'Showing ${jobs.length} jobs',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Expanded(child: _buildList(jobs)),
        ],
      ),
    );
  }

  Widget _buildList(List<Job> jobs) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded,
                  size: 40, color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text(_errorMessage!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              TextButton(onPressed: _fetchJobs, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (jobs.isEmpty) {
      return Center(
        child: Text('No jobs found',
            style:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)),
      );
    }
    return RefreshIndicator(
      onRefresh: _fetchJobs,
      color: AppColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.paddingL,
          0,
          AppDimensions.paddingL,
          32,
        ),
        itemCount: jobs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _JobCard(job: jobs[i]),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF045C1B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: 'Job Opportunities in ',
              style:
                  AppTextStyles.headlineSmall.copyWith(color: AppColors.white),
              children: [
                TextSpan(
                  text: 'Lagos',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: const Color(0xFFFACC15), // Yellow accent
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Find your next career opportunity in Lagos.\nBrowse local job listings from trusted employers.',
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 16),

          // Search
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search jobs or companies...',
                hintStyle: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textMuted),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textMuted, size: 20),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Type dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedType,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted),
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textPrimary),
                items: const [
                  DropdownMenuItem(
                      value: 'All Types', child: Text('All Types')),
                  DropdownMenuItem(
                      value: 'Full Time', child: Text('Full Time')),
                  DropdownMenuItem(
                      value: 'Part Time', child: Text('Part Time')),
                  DropdownMenuItem(value: 'Contract', child: Text('Contract')),
                  DropdownMenuItem(value: 'Remote', child: Text('Remote')),
                ],
                onChanged: (v) =>
                    setState(() => _selectedType = v ?? 'All Types'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JobCard extends StatefulWidget {
  final Job job;
  const _JobCard({required this.job});

  @override
  State<_JobCard> createState() => _JobCardState();
}

class _JobCardState extends State<_JobCard> {
  bool _saved = false;

  Job get job => widget.job;

  String get _postedAgo {
    final dt = DateTime.tryParse(job.publishedAt);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadowSm, blurRadius: 10, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary15,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.borderRadiusMD),
                ),
                child: const Icon(Icons.work_outline_rounded,
                    color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: AppTextStyles.titleMedium
                          .copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      job.company,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Category chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary15,
              borderRadius:
                  BorderRadius.circular(AppDimensions.borderRadiusFull),
            ),
            child: Text(
              job.category ?? job.jobType ?? 'General',
              style:
                  AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                job.location ?? 'Lagos',
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.schedule_rounded,
                  size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                _postedAgo,
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),

          const SizedBox(height: 8),

          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AppPageScaffold(
                  page: JobDetailPage(job: job),
                ),
              ),
            ),
            child: Text(
              'View details',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.primary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final source = job.sourceUrl;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(source == null || source.isEmpty
                            ? 'Application details are not available yet.'
                            : 'Apply through ${job.sourceName ?? 'the employer website'}.'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.borderRadiusMD),
                    ),
                  ),
                  child: Text('Apply Now',
                      style: AppTextStyles.labelLarge
                          .copyWith(color: AppColors.white)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _saved = !_saved),
                  icon: Icon(
                    _saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 16,
                  ),
                  label: Text(_saved ? 'Saved' : 'Save Job',
                      style: AppTextStyles.labelLarge
                          .copyWith(color: AppColors.textPrimary)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.borderRadiusMD),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
