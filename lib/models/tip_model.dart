class TipModel {
  String id;
  String title;
  String description;
  String category;

  TipModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
    };
  }

  factory TipModel.fromMap(String id, Map<String, dynamic> map) {
    return TipModel(
      id: id,
      title: map['title'],
      description: map['description'],
      category: map['category'],
    );
  }
}