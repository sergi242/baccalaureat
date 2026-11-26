/// A column of the grid ("Pays", "Animal"...).
class Category {
  const Category({required this.id, required this.name, this.custom = false});

  /// Stable id. Built-in ids match the dictionary files; custom ids start
  /// with `custom:`.
  final String id;
  final String name;
  final bool custom;

  static String customId(String name) => 'custom:${name.trim()}';

  @override
  bool operator ==(Object other) => other is Category && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
