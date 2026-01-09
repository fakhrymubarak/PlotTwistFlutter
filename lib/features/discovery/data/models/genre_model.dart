import '../../domain/entities/genre.dart';

class GenreModel extends Genre {
  const GenreModel({required super.id, required super.name});

  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
    );
  }

  factory GenreModel.fromDb(Map<String, dynamic> map) {
    return GenreModel(id: map['id'] as int, name: map['name'] as String? ?? '');
  }

  Map<String, dynamic> toDb({required int updatedAt}) {
    return {'id': id, 'name': name, 'updated_at': updatedAt};
  }
}
