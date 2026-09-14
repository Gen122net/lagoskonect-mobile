import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/marketplace_listing.dart';
import 'package:lagoskonnect/services/marketplace_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';

class ProductDetailPage extends StatefulWidget {
  final MarketplaceListing listing;

  const ProductDetailPage({super.key, required this.listing});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _userRating = 0;
  final TextEditingController _reviewController = TextEditingController();
  bool _submittingReview = false;

  late MarketplaceListing _listing = widget.listing;
  bool _loadingDetail = true;
  List<MarketplaceReview> _reviews = [];
  bool _loadingReviews = true;
  bool _togglingFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
    _loadReviews();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    final service = context.read<MarketplaceService>();
    final response = await service.fetchListingBySlug(widget.listing.slug);
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() => _listing = response.data!);
    }
    setState(() => _loadingDetail = false);
  }

  Future<void> _loadReviews() async {
    final service = context.read<MarketplaceService>();
    final response = await service.fetchReviews(_listing.id);
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() => _reviews = response.data!);
    }
    setState(() => _loadingReviews = false);
  }

  Future<void> _toggleFavorite() async {
    if (_togglingFavorite) return;
    setState(() => _togglingFavorite = true);
    final service = context.read<MarketplaceService>();
    final response = await service.toggleFavorite(_listing.id);
    if (!mounted) return;
    setState(() {
      _togglingFavorite = false;
      if (response.isSuccess && response.data != null) {
        _listing = _listing.copyWithFavorite(response.data!);
      }
    });
    if (response.isError) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Could not update favorite'),
      ));
    }
  }

  void _openListing(MarketplaceListing listing) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailPage(listing: listing)),
    );
  }

  Future<void> _submitReview() async {
    if (_userRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick a star rating first')),
      );
      return;
    }
    setState(() => _submittingReview = true);

    final service = context.read<MarketplaceService>();
    final response = await service.submitReview(
      _listing.id,
      rating: _userRating,
      comment: _reviewController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _submittingReview = false);

    if (response.isSuccess) {
      _reviewController.clear();
      setState(() => _userRating = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review submitted successfully!')),
      );
      _loadReviews();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.error?.message ?? 'Could not submit review')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final listing = _listing;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Marketplace > ${listing.title}',
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
        children: [
          // Main Product Image
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
            child: AspectRatio(
              aspectRatio: 16 / 11,
              child: Container(
                color: AppColors.surfaceHover,
                child: listing.images.isNotEmpty
                    ? Image.network(
                        listing.images.first,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.image_outlined, size: 80, color: AppColors.textMuted),
                      )
                    : (listing.image != null && listing.image!.isNotEmpty
                        ? Image.network(
                            listing.image!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_outlined, size: 80, color: AppColors.textMuted),
                          )
                        : const Icon(Icons.image_outlined, size: 80, color: AppColors.textMuted)),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Price & Actions Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderLight),
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      listing.formattedPrice,
                      style: AppTextStyles.displaySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (listing.isNegotiable) ...[
                      const SizedBox(width: 8),
                      Text('(Negotiable)',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted)),
                    ],
                  ],
                ),
                if (listing.unit != null && listing.unit!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'per ${listing.unit}',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                ],
                const SizedBox(height: 16),

                if (!listing.isMine) ...[
                  AppButton(
                    text: 'Send a Message',
                    leading: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Colors.white),
                    onPressed: () {
                      // TODO: Navigate to DM thread with the seller once DM
                      // service is wired up on mobile.
                    },
                  ),
                  const SizedBox(height: 10),
                  if (listing.contactPhone != null && listing.contactPhone!.isNotEmpty)
                    AppButton(
                      text: 'Call Seller',
                      variant: AppButtonVariant.outline,
                      leading: const Icon(Icons.phone_outlined, size: 18),
                      onPressed: () {},
                    ),
                  const SizedBox(height: 10),
                ],

                // Save & Share Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _togglingFavorite ? null : _toggleFavorite,
                        icon: Icon(
                          listing.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 18,
                          color: listing.isFavorite ? AppColors.error : AppColors.textPrimary,
                        ),
                        label: Text(listing.isFavorite ? 'Saved' : 'Save'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: BorderSide(
                            color: listing.isFavorite ? AppColors.error : AppColors.border,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusBtn),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.share_outlined, size: 18),
                        label: const Text('Share'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusBtn),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Safety Tips Card (Green background)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary15,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.shield_outlined, color: AppColors.primary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Safety tips',
                        style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Avoid sending any prepayments. Meet the seller in a safe, public place. Inspect the item to be sure it\'s what you need. Only pay once you are fully satisfied.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Category Tags
          Wrap(
            spacing: 8,
            children: [
              _buildTag(listing.type == 'service' ? 'Service' : 'Product', isPrimary: true),
              _buildTag(listing.category, isPrimary: false),
            ],
          ),

          const SizedBox(height: 12),

          // Product Title
          Text(
            listing.title,
            style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.w700, height: 1.3),
          ),

          const SizedBox(height: 8),

          // Location, Date & Views Row
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                listing.lgaName ?? '—',
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                _formatDate(listing.createdAt),
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.visibility_outlined, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                '${listing.views} views',
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Divider(color: AppColors.borderLight),
          const SizedBox(height: 16),

          // Description Section
          Text('Description', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (_loadingDetail)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Text(
              (listing.description == null || listing.description!.isEmpty)
                  ? 'No description provided.'
                  : listing.description!,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6),
            ),

          const SizedBox(height: 24),

          // Seller Profile Card
          if (listing.seller != null) _buildSellerCard(listing.seller!),

          const SizedBox(height: 28),

          // Ratings & Reviews Form
          Text('Ratings & Reviews', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),

          if (!listing.isMine)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Write a review', style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),

                  // Star Rating Picker
                  Row(
                    children: List.generate(5, (index) {
                      final starNumber = index + 1;
                      return GestureDetector(
                        onTap: () => setState(() => _userRating = starNumber),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Icon(
                            starNumber <= _userRating ? Icons.star_rounded : Icons.star_border_rounded,
                            color: starNumber <= _userRating ? AppColors.gold : AppColors.textMuted,
                            size: 28,
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: _reviewController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Share your experience with this seller...',
                      fillColor: AppColors.bg,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  AppButton(
                    text: 'Submit review',
                    isLoading: _submittingReview,
                    onPressed: _submitReview,
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),
          if (_loadingReviews)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_reviews.isEmpty)
            Text(
              'No reviews yet.',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
            )
          else
            ..._reviews.map(_buildReviewTile),

          if (listing.similar.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text('You May Also Like', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            SizedBox(
              height: 210,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: listing.similar.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) => _buildSimilarCard(listing.similar[index]),
              ),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSimilarCard(MarketplaceListing item) {
    return GestureDetector(
      onTap: () => _openListing(item),
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDimensions.borderRadiusLG - 1)),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Container(
                  color: AppColors.surfaceHover,
                  child: item.image != null && item.image!.isNotEmpty
                      ? Image.network(
                          item.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                              Icons.image_outlined, size: 32, color: AppColors.textMuted),
                        )
                      : const Icon(Icons.image_outlined, size: 32, color: AppColors.textMuted),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.formattedPrice,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSellerCard(MarketplaceSeller seller) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              seller.name.isNotEmpty ? seller.name[0].toUpperCase() : '?',
              style: AppTextStyles.titleMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  seller.name,
                  style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  seller.since != null ? 'Member since ${_formatDate(seller.since!)}' : 'LagosKonect member',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: seller.online ? AppColors.success : AppColors.textMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      seller.online ? 'Online now' : 'Offline',
                      style: AppTextStyles.caption.copyWith(
                        color: seller.online ? AppColors.success : AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewTile(MarketplaceReview review) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary15,
            child: Text(
              review.userName.isNotEmpty ? review.userName[0].toUpperCase() : '?',
              style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(review.userName, style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Row(
                      children: List.generate(5, (i) => Icon(
                            i < review.rating ? Icons.star_rounded : Icons.star_border_rounded,
                            size: 14,
                            color: AppColors.gold,
                          )),
                    ),
                  ],
                ),
                if (review.comment != null && review.comment!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(review.comment!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    return DateFormat('d MMMM y').format(dt.toLocal());
  }

  Widget _buildTag(String label, {required bool isPrimary}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isPrimary ? AppColors.primary : AppColors.surfaceHover,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: isPrimary ? AppColors.white : AppColors.textSecondary,
        ),
      ),
    );
  }
}
