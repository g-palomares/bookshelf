class Review {
  final String id;
  final String livroId;
  final String userId;
  final double rating;
  final String text;
  final DateTime date;
  final bool relido;
  final bool contemSpoiler;

  // Dados do livro preservados na avaliação.
  final String livroTitulo;
  final String livroAutor;
  final int livroAno;
  final String livroGenero;
  final String livroSinopse;

  Review({
    required this.id,
    required this.livroId,
    required this.userId,
    required this.rating,
    required this.text,
    required this.date,
    this.relido = false,
    this.contemSpoiler = false,
    this.livroTitulo = '',
    this.livroAutor = '',
    this.livroAno = 0,
    this.livroGenero = '',
    this.livroSinopse = '',
  });

  Review copyWith({
    String? id,
    double? rating,
    String? text,
    DateTime? date,
    bool? relido,
    bool? contemSpoiler,
    String? livroTitulo,
    String? livroAutor,
    int? livroAno,
    String? livroGenero,
    String? livroSinopse,
  }) {
    return Review(
      id: id ?? this.id,
      livroId: livroId,
      userId: userId,
      rating: rating ?? this.rating,
      text: text ?? this.text,
      date: date ?? this.date,
      relido: relido ?? this.relido,
      contemSpoiler: contemSpoiler ?? this.contemSpoiler,
      livroTitulo: livroTitulo ?? this.livroTitulo,
      livroAutor: livroAutor ?? this.livroAutor,
      livroAno: livroAno ?? this.livroAno,
      livroGenero: livroGenero ?? this.livroGenero,
      livroSinopse: livroSinopse ?? this.livroSinopse,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'livroId': livroId,
      'userId': userId,
      'rating': rating,
      'text': text,
      'date': date,
      'relido': relido,
      'contemSpoiler': contemSpoiler,
      'livroTitulo': livroTitulo,
      'livroAutor': livroAutor,
      'livroAno': livroAno,
      'livroGenero': livroGenero,
      'livroSinopse': livroSinopse,
    };
  }

  factory Review.fromMap(String id, Map<String, dynamic> map) {
    return Review(
      id: id,
      livroId: map['livroId'] ?? '',
      userId: map['userId'] ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      text: map['text'] ?? '',
      date: map['date'] is DateTime
          ? map['date']
          : (map['date'] as dynamic).toDate(),
      relido: map['relido'] ?? false,
      contemSpoiler: map['contemSpoiler'] ?? false,
      livroTitulo: map['livroTitulo'] ?? '',
      livroAutor: map['livroAutor'] ?? '',
      livroAno: map['livroAno'] ?? 0,
      livroGenero: map['livroGenero'] ?? '',
      livroSinopse: map['livroSinopse'] ?? '',
    );
  }
}
