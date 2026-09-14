class MarketplaceListing {
  final int id;
  final String type; // 'product' | 'service'
  final String category;
  final String title;
  final String slug;
  final double? price;
  final bool isNegotiable;
  final String? unit;
  final String? lgaName;
  final String status;
  final bool isFeatured;
  final int views;
  final double? rating;
  final int reviewCount;
  final String? image;
  final String? sellerName;
  final String createdAt;

  // Only present when fetched via getBySlug (full=true).
  final String? description;
  final List<String> images;
  final int? lgaId;
  final String? contactPhone;
  final int? sellerId;
  final bool isMine;
  final MarketplaceSeller? seller;
  final bool isFavorite;
  final List<MarketplaceListing> similar;

  const MarketplaceListing({
    required this.id,
    required this.type,
    required this.category,
    required this.title,
    required this.slug,
    this.price,
    required this.isNegotiable,
    this.unit,
    this.lgaName,
    required this.status,
    required this.isFeatured,
    required this.views,
    this.rating,
    required this.reviewCount,
    this.image,
    this.sellerName,
    required this.createdAt,
    this.description,
    this.images = const [],
    this.lgaId,
    this.contactPhone,
    this.sellerId,
    this.isMine = false,
    this.seller,
    this.isFavorite = false,
    this.similar = const [],
  });

  /// "₦26,000" / "Price on request" when null.
  String get formattedPrice {
    if (price == null) return 'Price on request';
    final s = price!.toStringAsFixed(price! % 1 == 0 ? 0 : 2);
    final parts = s.split('.');
    final digits = parts[0];
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    final whole = '₦$buf';
    return parts.length > 1 ? '$whole.${parts[1]}' : whole;
  }

  factory MarketplaceListing.fromJson(Map<String, dynamic> json) {
    return MarketplaceListing(
      id: json['id'] as int? ?? 0,
      type: json['type'] as String? ?? 'product',
      category: json['category'] as String? ?? 'General',
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble(),
      isNegotiable: json['isNegotiable'] as bool? ?? false,
      unit: json['unit'] as String?,
      lgaName: json['lgaName'] as String?,
      status: json['status'] as String? ?? 'active',
      isFeatured: json['isFeatured'] as bool? ?? false,
      views: json['views'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'] as int? ?? 0,
      image: json['image'] as String?,
      sellerName: json['sellerName'] as String?,
      createdAt: json['createdAt'] as String? ?? '',
      description: json['description'] as String?,
      images: (json['images'] as List?)?.map((e) => e as String).toList() ?? const [],
      lgaId: json['lgaId'] as int?,
      contactPhone: json['contactPhone'] as String?,
      sellerId: json['sellerId'] as int?,
      isMine: json['isMine'] as bool? ?? false,
      seller: json['seller'] is Map<String, dynamic>
          ? MarketplaceSeller.fromJson(json['seller'] as Map<String, dynamic>)
          : null,
      isFavorite: json['isFavorite'] as bool? ?? false,
      similar: (json['similar'] as List?)
              ?.map((e) => MarketplaceListing.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  /// Returns a copy with just [isFavorite] swapped — used for the optimistic
  /// UI update after the toggle-favorite call.
  MarketplaceListing copyWithFavorite(bool value) {
    return MarketplaceListing(
      id: id,
      type: type,
      category: category,
      title: title,
      slug: slug,
      price: price,
      isNegotiable: isNegotiable,
      unit: unit,
      lgaName: lgaName,
      status: status,
      isFeatured: isFeatured,
      views: views,
      rating: rating,
      reviewCount: reviewCount,
      image: image,
      sellerName: sellerName,
      createdAt: createdAt,
      description: description,
      images: images,
      lgaId: lgaId,
      contactPhone: contactPhone,
      sellerId: sellerId,
      isMine: isMine,
      seller: seller,
      isFavorite: value,
      similar: similar,
    );
  }

  static List<MarketplaceListing> listFromJson(dynamic data) {
    if (data is List) {
      return data
          .map((e) => MarketplaceListing.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}

class MarketplaceSeller {
  final int id;
  final String name;
  final String? username;
  final String? avatarUrl;
  final String? since;
  final bool online;

  const MarketplaceSeller({
    required this.id,
    required this.name,
    this.username,
    this.avatarUrl,
    this.since,
    this.online = false,
  });

  factory MarketplaceSeller.fromJson(Map<String, dynamic> json) {
    return MarketplaceSeller(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Seller',
      username: json['username'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      since: json['since'] as String?,
      online: json['online'] as bool? ?? false,
    );
  }
}

class MarketplaceReview {
  final int id;
  final int rating;
  final String? comment;
  final String? image;
  final String userName;
  final String? avatarUrl;
  final bool mine;
  final String createdAt;

  const MarketplaceReview({
    required this.id,
    required this.rating,
    this.comment,
    this.image,
    required this.userName,
    this.avatarUrl,
    required this.mine,
    required this.createdAt,
  });

  factory MarketplaceReview.fromJson(Map<String, dynamic> json) {
    return MarketplaceReview(
      id: json['id'] as int? ?? 0,
      rating: json['rating'] as int? ?? 0,
      comment: json['comment'] as String?,
      image: json['image'] as String?,
      userName: json['userName'] as String? ?? 'User',
      avatarUrl: json['avatarUrl'] as String?,
      mine: json['mine'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
