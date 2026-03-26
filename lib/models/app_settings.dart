class AppSettings {
  final int? id;
  final String key;
  final String value;

  AppSettings({this.id, required this.key, required this.value});

  Map<String, dynamic> toMap() {
    return {'id': id, 'key': key, 'value': value};
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(id: map['id'], key: map['key'], value: map['value']);
  }

  AppSettings copyWith({int? id, String? key, String? value}) {
    return AppSettings(
      id: id ?? this.id,
      key: key ?? this.key,
      value: value ?? this.value,
    );
  }
}
