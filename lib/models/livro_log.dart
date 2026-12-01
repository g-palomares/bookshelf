class LivroLog {
  final String id;
  final String autor;
  final String titulo;
  final int ano;
  final String genero;
  final String sinopse;
  final String? coverUrl;

  String get autorEAno => ano > 0 ? '$autor \u2022 $ano' : autor;

  LivroLog({
    required this.id,
    required this.autor,
    required this.titulo,
    required this.sinopse,
    required this.ano,
    required this.genero,
    this.coverUrl,
  });
}
