class CategoryModel {
  final String? id;
  final String name;
  final String icon;

  CategoryModel({this.id, required this.name, required this.icon});

  Map<String, dynamic> toMap() {
    return {if (id != null) 'id': id, 'name': name, 'icon': icon};
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id']?.toString(),
      name: map['name'] ?? '',
      icon: map['icon'] ?? '',
    );
  }
}
