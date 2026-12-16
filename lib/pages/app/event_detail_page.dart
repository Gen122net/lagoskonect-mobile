import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/community_event.dart';
import 'package:lagoskonnect/services/event_service.dart';

class EventDetailPage extends StatefulWidget {
  /// The list-level event; the full detail (description, highlights, related)
  /// is fetched from /events/:slug on open.
  final CommunityEvent event;

  const EventDetailPage({super.key, required this.event});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  late CommunityEvent _event = widget.event;
  bool _loadingDetail = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await context.read<EventService>().fetchBySlug(widget.event.slug);
    if (!mounted) return;
    setState(() {
      if (res.isSuccess && res.data != null) {
        _event = res.data!;
        _error = null;
      } else {
        _error = res.error?.message;
      }
      _loadingDetail = false;
    });
  }

  Future<void> _openTicket() async {
    final url = _event.ticketUrl;
    if (url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    final ok = uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the link.')),
      );
    }
  }

  IconData _icon(String name) {
    switch (name.toLowerCase()) {
      case 'music':
        return Icons.music_note_outlined;
      case 'food':
        return Icons.restaurant_outlined;
      case 'people':
      case 'users':
        return Icons.groups_outlined;
      case 'ticket':
        return Icons.confirmation_number_outlined;
      case 'clock':
      case 'time':
        return Icons.schedule_outlined;
      case 'pin':
      case 'location':
        return Icons.location_on_outlined;
      case 'trophy':
        return Icons.emoji_events_outlined;
      case 'mic':
        return Icons.mic_none_outlined;
      default:
        return Icons.star_outline_rounded;
    }
  }

  String? get _endLabel {
    final e = _event.end;
    if (e == null) return null;
    return DateFormat('EEE, d MMM • h:mm a').format(e.toUtc().add(const Duration(hours: 1)));
  }

  @override
  Widget build(BuildContext context) {
    final e = _event;
    final about = (e.description != null && e.description!.trim().isNotEmpty) ? e.description! : e.summary;
    final hasTicket = e.ticketUrl != null && e.ticketUrl!.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.bg,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black38,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.surfaceHover,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (e.imageUrl != null && e.imageUrl!.isNotEmpty)
                      Image.network(
                        e.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.image_outlined, size: 80, color: AppColors.textMuted),
                      )
                    else
                      const Icon(Icons.event_outlined, size: 80, color: AppColors.textMuted),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black54, Colors.transparent, Colors.transparent],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              transform: Matrix4.translationValues(0, -20, 0),
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (e.categoryLabel.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary15,
                          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                        ),
                        child: Text(e.categoryLabel,
                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _endLabel != null ? '${e.whenLabel}  →  $_endLabel' : e.whenLabel,
                            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(e.title, style: AppTextStyles.displaySmall.copyWith(fontSize: 22)),
                    if (e.tagline != null && e.tagline!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(e.tagline!,
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                    ],
                    const SizedBox(height: 16),
                    if (e.goingLabel != null)
                      Row(
                        children: [
                          const Icon(Icons.people_alt_outlined, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(e.goingLabel!,
                              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    const SizedBox(height: 20),
                    if ((e.venue ?? '').isNotEmpty || (e.lgaName ?? '').isNotEmpty)
                      _infoRow(
                        Icons.location_on_outlined,
                        [e.venue, e.lgaName].where((s) => s != null && s.isNotEmpty).join(' · '),
                      ),
                    if ((e.organizer ?? '').isNotEmpty) _infoRow(Icons.badge_outlined, 'By ${e.organizer}'),
                    if (e.capacity != null) _infoRow(Icons.event_seat_outlined, 'Capacity: ${e.capacity}'),
                    const SizedBox(height: 16),
                    if (about != null && about.trim().isNotEmpty) ...[
                      Text('About', style: AppTextStyles.titleLarge),
                      const SizedBox(height: 12),
                      Text(about,
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6)),
                    ],
                    if (_loadingDetail)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                    if (_error != null && !_loadingDetail)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text('Some details couldn\'t be loaded.',
                            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                      ),
                    if (e.highlights.isNotEmpty) ...[
                      const SizedBox(height: 28),
                      Text('Highlights', style: AppTextStyles.titleLarge),
                      const SizedBox(height: 12),
                      ...e.highlights.map((h) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary15,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(_icon(h.icon), size: 18, color: AppColors.primary),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(h.title,
                                          style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600)),
                                      if (h.text.isNotEmpty)
                                        Text(h.text,
                                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                    if (e.related.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text('More like this', style: AppTextStyles.titleLarge),
                      const SizedBox(height: 12),
                      ...e.related.map((r) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(r.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600)),
                            subtitle: Text(r.whenLabel, style: AppTextStyles.caption),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (_) => EventDetailPage(event: r)),
                            ),
                          )),
                    ],
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: hasTicket ? _openTicket : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.primary40,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(hasTicket ? 'Get Ticket' : 'No ticket needed',
                    style: AppTextStyles.labelLarge.copyWith(color: Colors.white)),
                Text(e.priceLabel, style: AppTextStyles.labelLarge.copyWith(color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}
