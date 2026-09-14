import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/marketplace_listing.dart';
import 'package:lagoskonnect/services/marketplace_service.dart';
import 'package:lagoskonnect/pages/app/product_detail_page.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';

class MarketplacePage extends StatefulWidget {
  const MarketplacePage({super.key});

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  int _tab = 0;
  final _tabs = const ['All', 'Products', 'Services'];

  final _searchController = TextEditingController();
  List<MarketplaceListing> _items = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchListings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String? get _typeFilter => switch (_tab) {
        1 => 'product',
        2 => 'service',
        _ => null,
      };

  Future<void> _fetchListings() async {
    setState(() => _isLoading = true);

    final service = context.read<MarketplaceService>();
    final response = await service.fetchListings(
      type: _typeFilter,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      setState(() {
        _items = response.data!.data;
        _errorMessage = null;
      });
    } else {
      setState(() =>
          _errorMessage = response.error?.message ?? 'Failed to load listings');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text('Marketplace', style: AppTextStyles.headlineSmall),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Chips
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingL),
              itemCount: _tabs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final active = _tab == i;
                return ChoiceChip(
                  label: Text(_tabs[i]),
                  selected: active,
                  onSelected: (_) {
                    setState(() => _tab = i);
                    _fetchListings();
                  },
                  selectedColor: AppColors.primary,
                  labelStyle: AppTextStyles.labelMedium.copyWith(
                    color: active ? AppColors.white : AppColors.textPrimary,
                  ),
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                      color: active ? AppColors.primary : AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.borderRadiusFull),
                  ),
                  showCheckmark: false,
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Search
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _fetchListings(),
              decoration: InputDecoration(
                hintText: 'Search products, services, or locations...',
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.bg,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.paddingL,
              0,
              AppDimensions.paddingL,
              8,
            ),
            child: Text(
              _isLoading ? 'Loading…' : 'Showing ${_items.length} listings',
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),

          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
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
              TextButton(onPressed: _fetchListings, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      return Center(
        child: Text('No listings yet',
            style:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchListings,
      color: AppColors.primary,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.paddingL,
          0,
          AppDimensions.paddingL,
          24,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: _items.length,
        itemBuilder: (_, i) {
          final item = _items[i];
          return _ListingCard(
            item: item,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AppPageScaffold(
                    page: ProductDetailPage(listing: item),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final MarketplaceListing item;
  final VoidCallback onTap;
  const _ListingCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        item.image ?? (item.images.isNotEmpty ? item.images.first : null);

    return Material(
      color: AppColors.bg,
      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(14)),
                      child: Container(
                        color: AppColors.surfaceHover,
                        child: imageUrl != null && imageUrl.isNotEmpty
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                    Icons.image_outlined,
                                    color: AppColors.textMuted,
                                    size: 40),
                              )
                            : const Icon(Icons.image_outlined,
                                color: AppColors.textMuted, size: 40),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.type == 'service' ? 'Service' : 'Product',
                          style: AppTextStyles.labelSmall
                              .copyWith(color: AppColors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMedium),
                    const SizedBox(height: 4),
                    Text(
                      item.formattedPrice,
                      style: AppTextStyles.titleSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700),
                    ),
                    if (item.unit != null && item.unit!.isNotEmpty)
                      Text(
                        'per ${item.unit}',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    const SizedBox(height: 4),
                    if (item.rating != null)
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 14, color: AppColors.gold),
                          const SizedBox(width: 2),
                          Text(
                            '${item.rating!.toStringAsFixed(1)} (${item.reviewCount})',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 12, color: AppColors.textMuted),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(item.lgaName ?? '—',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textMuted, fontSize: 10)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
