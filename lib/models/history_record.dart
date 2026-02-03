class HistoryRecord {
  final String id;
  final String menuItemId;
  final String menuName;
  final DateTime decidedAt;

  HistoryRecord({
    required this.id,
    required this.menuItemId,
    required this.menuName,
    required this.decidedAt,
  });

  factory HistoryRecord.fromJson(Map<String, dynamic> json) {
    return HistoryRecord(
      id: json['id'] as String,
      menuItemId: json['menu_item_id'] as String,
      menuName: json['menu_name'] as String,
      decidedAt: DateTime.parse(json['decided_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menu_item_id': menuItemId,
      'menu_name': menuName,
      'decided_at': decidedAt.toIso8601String(),
    };
  }
}
