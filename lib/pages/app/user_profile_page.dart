import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/marketplace_listing.dart';
import 'package:lagoskonnect/models/public_profile.dart';
import 'package:lagoskonnect/models/reel.dart';
import 'package:lagoskonnect/pages/app/dm_thread_page.dart';
import 'package:lagoskonnect/pages/app/product_detail_page.dart';
import 'package:lagoskonnect/pages/app/single_reel_page.dart';
import 'package:lagoskonnect/services/api_client.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/dm_service.dart';
import 'package:lagoskonnect/services/marketplace_service.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/services/user_service.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';

/// Opens another member's public profile from a chat message, a reel or a
/// comment. [label] is whatever the UI shows for that person ("username",
/// "@username" or a display name) — if it can't be a username, the profile
/// can't be looked up, so say so instead of opening a page that will 404.
void openUserProfile(BuildContext context, String? label) {
  final username = UserService.usernameFrom(label);
  if (username == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This member\'s profile isn\'t available.')),
    );
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => UserProfilePage(username: username)),
  );
}

class UserProfilePage extends StatefulWidget {
  final String username;
  const UserProfilePage({super.key, required this.username});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  PublicProfile? _profile;
  List<Reel> _reels = [];
  List<MarketplaceListing> _listings = [];
  bool _loading = true;
  bool _startingChat = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await context.read<UserService>().fetchProfile(widget.username);
    if (!mounted) return;
    setState(() {
      if (res.isSuccess && res.data != null) {
        _profile = res.data;
      } else {
        _error = res.error?.message ?? 'Could not load this profile.';
      }
      _loading = false;
    });
    final p = _profile;
    if (p != null && !p.isPrivate && p.id != null) _loadExtras(p);
  }

  /// Their reels and marketplace listings load after the header so the page
  /// appears immediately; either section simply stays hidden when empty.
  Future<void> _loadExtras(PublicProfile p) async {
    final reelService = context.read<ReelService>();
    final marketService = context.read<MarketplaceService>();
    final results = await Future.wait([
      if (p.reelCount > 0) reelService.fetchReelsByUser(p.id!) else Future.value(null),
      marketService.fetchUserListings(p.id!),
    ]);
    if (!mounted) return;
    final reelRes = results[0];
    final listRes = results[1];
    setState(() {
      if (reelRes is ApiResponse<PaginatedResult<Reel>> && reelRes.isSuccess && reelRes.data != null) {
        _reels = reelRes.data!.data;
      }
      if (listRes is ApiResponse<List<MarketplaceListing>> && listRes.isSuccess && listRes.data != null) {
        _listings = listRes.data!;
      }
    });
  }

  Future<void> _message(PublicProfile p) async {
    if (p.id == null || _startingChat) return;
    setState(() => _startingChat = true);
    final res = await context.read<DmService>().startConversation(p.id!);
    if (!mounted) return;
    setState(() => _startingChat = false);
    if (res.isSuccess && res.data != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AppPageScaffold(
            currentIndex: 2,
            page: DmThreadPage(conversation: res.data!),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.error?.message ?? 'Could not start the conversation.')),
      );
    }
  }

  String _count(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text('@${widget.username}', style: AppTextStyles.titleMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: 12),
                        TextButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : p == null
                  ? const SizedBox.shrink()
                  : ListView(
                      padding: const EdgeInsets.all(AppDimensions.paddingL),
                      children: [
                        Center(
                          child: AvatarWidget(
                            imageUrl: p.avatarUrl,
                            fallbackText: (p.name?.isNotEmpty ?? false) ? p.name : p.username,
                            size: 104,
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (p.isPrivate) ...[
                          Center(
                            child: Text('@${p.username}',
                                style: AppTextStyles.headlineMedium),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.lock_outline_rounded, color: AppColors.textMuted),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text('This profile is private.',
                                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  (p.name?.isNotEmpty ?? false) ? p.name! : p.username,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.headlineMedium,
                                ),
                              ),
                              if (p.isVerified) ...[
                                const SizedBox(width: 6),
                                const Icon(Icons.verified_rounded, color: AppColors.primary, size: 20),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Center(
                            child: Text('@${p.username}',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                          ),
                          if (p.lgaName != null && p.lgaName!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.location_on_outlined, size: 15, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text('${p.lgaName} LGA',
                                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                              ],
                            ),
                          ],
                          if (p.id != null && p.id != context.read<AuthService>().currentUser?.id) ...[
                            const SizedBox(height: 16),
                            Center(
                              child: FilledButton.icon(
                                onPressed: _startingChat ? null : () => _message(p),
                                icon: _startingChat
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                                label: const Text('Message'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(child: _stat(_count(p.reelCount), 'REELS')),
                              const SizedBox(width: 10),
                              Expanded(child: _stat(_count(p.totalLikes), 'LIKES')),
                            ],
                          ),
                          if (DateTime.tryParse(p.createdAt ?? '') != null) ...[
                            const SizedBox(height: 20),
                            Center(
                              child: Text(
                                'Member since ${DateFormat('MMMM y').format(DateTime.parse(p.createdAt!))}',
                                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                              ),
                            ),
                          ],
                          if (_reels.isNotEmpty) ...[
                            const SizedBox(height: 28),
                            Text('Reels',
                                style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 12),
                            GridView.count(
                              crossAxisCount: 3,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 9 / 14,
                              children: _reels.map(_reelTile).toList(),
                            ),
                          ],
                          if (_listings.isNotEmpty) ...[
                            const SizedBox(height: 28),
                            Text('Listings',
                                style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 12),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.85,
                              children: _listings.map(_listingTile).toList(),
                            ),
                          ],
                        ],
                      ],
                    ),
    );
  }

  Widget _reelTile(Reel r) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SingleReelPage(reel: r)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: AppColors.darkSurface),
            if (r.thumbnailUrl != null && r.thumbnailUrl!.isNotEmpty)
              Image.network(r.thumbnailUrl!, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            const Center(child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 30)),
            Positioned(
              left: 6,
              bottom: 6,
              child: Row(
                children: [
                  const Icon(Icons.favorite, size: 12, color: Colors.white),
                  const SizedBox(width: 3),
                  Text(_count(r.likes),
                      style: AppTextStyles.caption.copyWith(color: Colors.white, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listingTile(MarketplaceListing l) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProductDetailPage(listing: l)),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDimensions.borderRadiusMD - 1)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: AppColors.surfaceHover),
                    if (l.image != null && l.image!.isNotEmpty)
                      Image.network(l.image!, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                    if (l.status == 'sold')
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          color: Colors.black87,
                          child: const Text('SOLD', style: TextStyle(color: Colors.white, fontSize: 10)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(l.formattedPrice,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
