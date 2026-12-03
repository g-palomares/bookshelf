import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/livro_log.dart';
import '../models/review.dart';

const _maxExcerpt = 200;
final _openLibraryWorkId = RegExp(r'^OL\d+W$');

String _stars(double rating) {
  final full = rating.floor();
  final half = (rating - full) >= 0.5;
  return '★' * full + (half ? '½' : '');
}

String _formatRating(double rating) {
  final value = rating % 1 == 0
      ? rating.toInt().toString()
      : rating.toStringAsFixed(1);
  return value.replaceAll('.', ',');
}

String _excerpt(String text) {
  if (text.runes.length <= _maxExcerpt) return text;
  final cut = String.fromCharCodes(text.runes.take(_maxExcerpt));
  return '${cut.trimRight()}…';
}

String buildReviewShareText(Review review, LivroLog book) {
  final verb = review.relido ? 'Reli' : 'Li';
  final hasAuthor = book.autor.isNotEmpty && book.autor != 'Autor desconhecido';

  final lines = <String>[
    '📖 $verb "${book.titulo}"${hasAuthor ? ', de ${book.autor}' : ''}',
    '${_stars(review.rating)} (${_formatRating(review.rating)}/5)',
  ];

  final text = review.text.trim();
  if (text.isNotEmpty) {
    lines.add('');
    lines.add(
      review.contemSpoiler
          ? 'Minha avaliação contém spoilers, confira no app!'
          : '"${_excerpt(text)}"',
    );
  }

  if (_openLibraryWorkId.hasMatch(book.id)) {
    lines.add('');
    lines.add('https://openlibrary.org/works/${book.id}');
  }

  return lines.join('\n');
}

Future<void> shareReview(
  BuildContext context,
  Review review,
  LivroLog book,
) async {
  final box = context.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(
    ShareParams(
      text: buildReviewShareText(review, book),
      subject: 'Minha avaliação de ${book.titulo}',
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    ),
  );
}
