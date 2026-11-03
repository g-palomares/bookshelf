import 'package:flutter/material.dart';

import '../models/livro_log.dart';

class BookCover extends StatelessWidget {
  final LivroLog book;
  final double width;
  final double height;

  const BookCover({
    super.key,
    required this.book,
    this.width = 90,
    this.height = 130,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = _syntheticCover();
    final url = book.coverUrl;
    if (url == null) return fallback;
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : fallback,
      ),
    );
  }

  Widget _syntheticCover() {
    final colors = _colorsFromTitle(book.titulo);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: Text(
        book.titulo,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  List<Color> _colorsFromTitle(String title) {
    final hash = title.codeUnits.fold<int>(0, (a, b) => a + b);
    final palette = [
      [const Color(0xFF264653), const Color(0xFF2A9D8F)],
      [const Color(0xFF6A4C93), const Color(0xFF1982C4)],
      [const Color(0xFFBC4749), const Color(0xFF6A040F)],
      [const Color(0xFF283618), const Color(0xFF606C38)],
      [const Color(0xFF3D348B), const Color(0xFF7678ED)],
    ];
    return palette[hash % palette.length];
  }
}
