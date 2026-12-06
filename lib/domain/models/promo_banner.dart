class PromoBanner {
  final String id;
  final String title;
  final String subtitle;
  final String badgeText;
  final String promoCode;
  final String gradientStartHex;
  final String gradientEndHex;
  final String? targetCategoryId;

  const PromoBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.promoCode,
    required this.gradientStartHex,
    required this.gradientEndHex,
    this.targetCategoryId,
  });

  PromoBanner copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? badgeText,
    String? promoCode,
    String? gradientStartHex,
    String? gradientEndHex,
    String? targetCategoryId,
  }) {
    return PromoBanner(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      badgeText: badgeText ?? this.badgeText,
      promoCode: promoCode ?? this.promoCode,
      gradientStartHex: gradientStartHex ?? this.gradientStartHex,
      gradientEndHex: gradientEndHex ?? this.gradientEndHex,
      targetCategoryId: targetCategoryId ?? this.targetCategoryId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'badgeText': badgeText,
      'promoCode': promoCode,
      'gradientStartHex': gradientStartHex,
      'gradientEndHex': gradientEndHex,
      'targetCategoryId': targetCategoryId,
    };
  }

  factory PromoBanner.fromJson(Map<String, dynamic> json) {
    return PromoBanner(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      badgeText: json['badgeText'] as String,
      promoCode: json['promoCode'] as String,
      gradientStartHex: json['gradientStartHex'] as String,
      gradientEndHex: json['gradientEndHex'] as String,
      targetCategoryId: json['targetCategoryId'] as String?,
    );
  }
}
