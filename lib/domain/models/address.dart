class Address {
  final String id;
  final String label;
  final String fullName;
  final String phone;
  final String city;
  final String area;
  final String streetAddress;
  final String landmark;
  final bool isDefault;

  const Address({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.city,
    required this.area,
    required this.streetAddress,
    this.landmark = '',
    this.isDefault = false,
  });

  String get formattedSummary {
    final base = '$streetAddress, $area, $city';
    return landmark.isNotEmpty ? '$base (Near $landmark)' : base;
  }

  Address copyWith({
    String? id,
    String? label,
    String? fullName,
    String? phone,
    String? city,
    String? area,
    String? streetAddress,
    String? landmark,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      label: label ?? this.label,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      area: area ?? this.area,
      streetAddress: streetAddress ?? this.streetAddress,
      landmark: landmark ?? this.landmark,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'fullName': fullName,
      'phone': phone,
      'city': city,
      'area': area,
      'streetAddress': streetAddress,
      'landmark': landmark,
      'isDefault': isDefault,
    };
  }

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String,
      label: json['label'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      city: json['city'] as String,
      area: json['area'] as String,
      streetAddress: json['streetAddress'] as String,
      landmark: json['landmark'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
