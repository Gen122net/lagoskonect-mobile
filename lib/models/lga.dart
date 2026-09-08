class LGA {
  final int id;
  final String name;
  final String state;
  final String region;

  LGA({
    required this.id,
    required this.name,
    required this.state,
    required this.region,
  });

  factory LGA.fromJson(Map<String, dynamic> json) {
    return LGA(
      id: json['id'] as int,
      name: json['name'] as String,
      state: json['state'] as String? ?? 'Lagos',
      region: json['region'] as String? ?? 'west',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'state': state,
        'region': region,
      };

  static List<LGA> listFromJson(dynamic data) {
    if (data is List) {
      return data.map((e) => LGA.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }
}
