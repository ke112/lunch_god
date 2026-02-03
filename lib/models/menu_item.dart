class MenuItem {
  final String id;
  final String name;
  final DateTime createdAt;

  MenuItem({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class DecideResponse {
  final MenuItem selectedMenu;
  final List<MenuItem> allMenus;

  DecideResponse({
    required this.selectedMenu,
    required this.allMenus,
  });

  factory DecideResponse.fromJson(Map<String, dynamic> json) {
    return DecideResponse(
      selectedMenu: MenuItem.fromJson(json['selected_menu'] as Map<String, dynamic>),
      allMenus: (json['all_menus'] as List<dynamic>)
          .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
