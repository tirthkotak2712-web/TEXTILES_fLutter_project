class Address {
  const Address({
    required this.id,
    required this.label,
    required this.name,
    required this.lines,
    required this.phone,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String name;
  final String lines;
  final String phone;
  final bool isDefault;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        name: json['name'] as String? ?? '',
        lines: json['lines'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        isDefault: json['isDefault'] as bool? ?? false,
      );

  Address copyWith({bool? isDefault, String? label, String? lines}) => Address(
        id: id,
        label: label ?? this.label,
        name: name,
        lines: lines ?? this.lines,
        phone: phone,
        isDefault: isDefault ?? this.isDefault,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'name': name,
        'lines': lines,
        'phone': phone,
        'isDefault': isDefault,
      };
}
