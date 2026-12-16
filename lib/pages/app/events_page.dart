import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/community_event.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/event_service.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/pages/app/event_detail_page.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final _scroll = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  EventMeta? _meta;
  String? _category; // null = All
  String _query = '';

  List<CommunityEvent> _featured = [];
  List<CommunityEvent> _events = [];
  int _page = 1;
  bool _hasMore = true;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadMeta();
    _reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 300) _loadMore();
  }

  Future<void> _loadMeta() async {
    final res = await context.read<EventService>().fetchMeta();
    if (!mounted || !res.isSuccess) return;
    setState(() => _meta = res.data);
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
      _page = 1;
      _hasMore = true;
      _events = [];
    });
    final service = context.read<EventService>();
    final showFeatured = _category == null && _query.isEmpty;

    final results = await Future.wait([
      service.fetchEvents(page: 1, category: _category, search: _query),
      if (showFeatured) service.fetchEvents(perPage: 6, featuredOnly: true),
    ]);
    if (!mounted) return;

    final list = results[0];
    if (list.isSuccess && list.data != null) {
      setState(() {
        _events = list.data!.data;
        _hasMore = list.data!.hasMore;
        _page = 2;
        _featured = showFeatured && results.length > 1 && results[1].isSuccess && results[1].data != null
            ? results[1].data!.data
            : [];
        _loading = false;
      });
    } else {
      setState(() {
        _error = list.error?.message ?? 'Could not load events.';
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    final res = await context.read<EventService>().fetchEvents(
          page: _page,
          category: _category,
          search: _query,
        );
    if (!mounted) return;
    setState(() {
      if (res.isSuccess && res.data != null) {
        _events = [..._events, ...res.data!.data];
        _hasMore = res.data!.hasMore;
        _page++;
      } else {
        _hasMore = false;
      }
      _loadingMore = false;
    });
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      final q = v.trim();
      if (q == _query) return;
      _query = q;
      _reload();
    });
    setState(() {});
  }

  void _pickCategory(String? slug) {
    if (slug == _category) return;
    _category = slug;
    _reload();
  }

  void _open(CommunityEvent e) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventDetailPage(event: e)));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final firstName = (user?.displayName ?? '').split(' ').first;
    final chips = <MapEntry<String?, String>>[
      const MapEntry(null, 'All'),
      ...?_meta?.categories
          .where((c) => c.count > 0 || c.slug == _category)
          .map((c) => MapEntry<String?, String>(c.slug, c.label)),
    ];
    final canPop = Navigator.of(context).canPop();
    final activeLabel = _category == null
        ? null
        : chips.firstWhere((c) => c.key == _category, orElse: () => const MapEntry(null, '')).value;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            _loadMeta();
            await _reload();
          },
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppDimensions.paddingL, 16, AppDimensions.paddingL, 16),
                  child: Row(
                    children: [
                      if (canPop)
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      AvatarWidget(
                        size: 40,
                        imageUrl: user?.avatarUrl,
                        fallbackText: firstName.isEmpty ? 'U' : firstName,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(firstName.isEmpty ? 'Events' : 'Hi $firstName',
                                style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                            Text(
                              user?.lgaName != null ? 'Find events near ${user!.lgaName}' : 'Find events in Lagos',
                              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search for events',
                      prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            ),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                        borderSide: const BorderSide(color: AppColors.borderLight),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                        borderSide: const BorderSide(color: AppColors.borderLight),
                      ),
                    ),
                  ),
                ),
              ),
              if (chips.length > 1)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 8),
                    child: SizedBox(
                      height: 36,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                        scrollDirection: Axis.horizontal,
                        itemCount: chips.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final active = _category == chips[i].key;
                          return ChoiceChip(
                            label: Text(chips[i].value),
                            selected: active,
                            onSelected: (_) => _pickCategory(chips[i].key),
                            selectedColor: AppColors.primary,
                            labelStyle: AppTextStyles.labelMedium
                                .copyWith(color: active ? AppColors.white : AppColors.textPrimary),
                            backgroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            showCheckmark: false,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              if (_featured.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppDimensions.paddingL, 16, AppDimensions.paddingL, 12),
                        child: Text('Top Events in Lagos',
                            style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      SizedBox(
                        height: 250,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                          scrollDirection: Axis.horizontal,
                          itemCount: _featured.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 16),
                          itemBuilder: (context, i) => _topEventCard(_featured[i]),
                        ),
                      ),
                    ],
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppDimensions.paddingL, 24, AppDimensions.paddingL, 12),
                  child: Text(
                    _query.isNotEmpty
                        ? 'Results for "$_query"'
                        : activeLabel != null && activeLabel.isNotEmpty
                            ? '$activeLabel events'
                            : 'Upcoming events',
                    style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (_loading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (_error != null)
                SliverToBoxAdapter(child: _message(_error!, retry: true))
              else if (_events.isEmpty)
                SliverToBoxAdapter(
                  child: _message(
                    _meta != null && !_meta!.enabled
                        ? 'Events aren\'t available right now. Check back soon.'
                        : _query.isNotEmpty || _category != null
                            ? 'No events match that. Try another search or category.'
                            : 'No upcoming events yet. Check back soon.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _listEventCard(_events[i]),
                      childCount: _events.length,
                    ),
                  ),
                ),
              if (_loadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _message(String text, {bool retry = false}) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Column(
        children: [
          const Icon(Icons.event_busy_outlined, size: 40, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(text,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
          if (retry) TextButton(onPressed: _reload, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _eventImage(CommunityEvent e, {required double height, double? width}) {
    final url = e.imageUrl;
    return Container(
      height: height,
      width: width ?? double.infinity,
      color: AppColors.surfaceHover,
      child: url != null && url.isNotEmpty
          ? Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, color: AppColors.textMuted),
            )
          : const Icon(Icons.event_outlined, color: AppColors.textMuted),
    );
  }

  Widget _topEventCard(CommunityEvent e) {
    return GestureDetector(
      onTap: () => _open(e),
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: _eventImage(e, height: 120),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(e.whenLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(e.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (e.goingLabel != null)
                        Expanded(
                          child: Text(e.goingLabel!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                        )
                      else
                        const Spacer(),
                      Text(e.priceLabel,
                          style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listEventCard(CommunityEvent e) {
    return GestureDetector(
      onTap: () => _open(e),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _eventImage(e, height: 70, width: 70),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(e.whenLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 10)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(e.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                  if (e.venue != null && e.venue!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(e.venue!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(e.priceLabel, style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}
