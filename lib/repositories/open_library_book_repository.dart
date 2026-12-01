import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/livro_log.dart';
import 'livro_repository_mock.dart' show BookRepository;

class OpenLibraryBookRepository implements BookRepository {
  OpenLibraryBookRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const _host = 'openlibrary.org';

  static const _userAgent = 'BookshelfApp/1.0 (gustavo21palomares@gmail.com)';
  static const _fields =
      'key,title,author_name,first_publish_year,cover_i,subject';
  static final _workId = RegExp(r'^OL\d+W$');
  static const _ignoredSubjects = [
    'accessible',
    'protected daisy',
    'in library',
    'large type',
    'reading level',
    'overdrive',
    'lending',
    'nyt:',
  ];

  final Map<String, LivroLog> _cache = {};
  final Set<String> _detailed = {};
  List<LivroLog>? _featured;

  final Duration _gap = kIsWeb
      ? const Duration(milliseconds: 1100)
      : const Duration(milliseconds: 400);
  DateTime _nextSlot = DateTime.now();

  Future<Map<String, dynamic>?> _getJson(Uri uri) async {
    final now = DateTime.now();
    final start = _nextSlot.isAfter(now) ? _nextSlot : now;
    _nextSlot = start.add(_gap);
    final wait = start.difference(now);
    if (wait > Duration.zero) await Future.delayed(wait);

    final res = await _client
        .get(uri, headers: {if (!kIsWeb) 'User-Agent': _userAgent})
        .timeout(const Duration(seconds: 12));
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) {
      throw Exception('Open Library respondeu ${res.statusCode}');
    }
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  String _coverUrl(Object coverId) =>
      'https://covers.openlibrary.org/b/id/$coverId-M.jpg';

  String _pickGenre(Iterable<String> subjects) {
    for (final s in subjects) {
      final l = s.toLowerCase();
      if (_ignoredSubjects.any(l.contains)) continue;
      return s;
    }
    return 'Sem gênero';
  }

  String _parseDescription(dynamic raw) {
    var text = '';
    if (raw is String) {
      text = raw;
    } else if (raw is Map && raw['value'] is String) {
      text = raw['value'] as String;
    }
    text = text.split('----------').first.trim();
    return text.isEmpty ? 'Sinopse não disponível.' : text;
  }

  LivroLog _remember(LivroLog b) {
    if (_detailed.contains(b.id)) return _cache[b.id]!;
    _cache[b.id] = b;
    return b;
  }

  List<LivroLog> _parseDocs(
    Map<String, dynamic> json, {
    bool requireCover = false,
  }) {
    final docs = (json['docs'] as List?) ?? const [];
    final result = <LivroLog>[];
    for (final d in docs) {
      if (d is! Map<String, dynamic>) continue;
      final key = d['key'];
      final title = d['title'];
      if (key is! String || title is! String) continue;
      final coverId = d['cover_i'];
      if (requireCover && coverId == null) continue;
      final authors =
          (d['author_name'] as List?)?.whereType<String>().toList() ??
          const <String>[];
      final subjects =
          (d['subject'] as List?)?.whereType<String>() ?? const <String>[];
      result.add(
        _remember(
          LivroLog(
            id: key.split('/').last,
            titulo: title,
            autor: authors.isEmpty ? 'Autor desconhecido' : authors.first,
            ano: (d['first_publish_year'] as num?)?.toInt() ?? 0,
            genero: _pickGenre(subjects),
            sinopse: '',
            coverUrl: coverId == null ? null : _coverUrl(coverId),
          ),
        ),
      );
    }
    return result;
  }

  // ---- interface BookRepository ----
  @override
  @override
  Future<List<LivroLog>> getAllBooks() async {
    if (_featured != null) return _featured!;
    var books = await _fetchFeatured(sorted: true);
    if (books.isEmpty) books = await _fetchFeatured(sorted: false);
    final result = books.take(12).toList();
    if (result.isNotEmpty) _featured = result;
    return result;
  }

  Future<List<LivroLog>> _fetchFeatured({required bool sorted}) async {
    final json = await _getJson(
      Uri.https(_host, '/search.json', {
        'q': 'subject:fiction',
        if (sorted) 'sort': 'rating',
        'limit': '30',
        'fields': _fields,
      }),
    );
    return _parseDocs(json ?? const {}, requireCover: true);
  }

  @override
  Future<List<LivroLog>> searchBooks(String query) async {
    final q = query.trim();
    if (q.isEmpty) return getAllBooks();
    final json = await _getJson(
      Uri.https(_host, '/search.json', {
        'q': q,
        'limit': '20',
        'fields': _fields,
      }),
    );
    return _parseDocs(json ?? const {});
  }

  @override
  Future<LivroLog?> getBookById(String id) async {
    // Ids antigos do mock (b1..b6) não existem na Open Library.
    if (!_workId.hasMatch(id)) return null;
    if (_detailed.contains(id)) return _cache[id];

    final work = await _getJson(Uri.https(_host, '/works/$id.json'));
    if (work == null) return null;

    final base = _cache[id] ?? await _buildFromWork(id, work);
    final full = LivroLog(
      id: base.id,
      titulo: base.titulo,
      autor: base.autor,
      ano: base.ano,
      genero: base.genero,
      sinopse: _parseDescription(work['description']),
      coverUrl: base.coverUrl,
    );
    _cache[id] = full;
    _detailed.add(id);
    return full;
  }

  Future<LivroLog> _buildFromWork(String id, Map<String, dynamic> work) async {
    var autor = 'Autor desconhecido';
    final authors = work['authors'];
    if (authors is List && authors.isNotEmpty) {
      final first = authors.first;
      final authorKey = (first is Map && first['author'] is Map)
          ? first['author']['key'] as String?
          : null;
      if (authorKey != null) {
        try {
          final a = await _getJson(Uri.https(_host, '$authorKey.json'));
          final name = a?['name'];
          if (name is String && name.isNotEmpty) autor = name;
        } catch (_) {}
      }
    }

    final date = work['first_publish_date'];
    final yearMatch = date is String ? RegExp(r'\d{4}').firstMatch(date) : null;

    final covers = work['covers'];
    final coverId = covers is List
        ? covers.firstWhere((c) => c is int && c > 0, orElse: () => null)
        : null;

    final subjects =
        (work['subjects'] as List?)?.whereType<String>() ?? const <String>[];

    return LivroLog(
      id: id,
      titulo: (work['title'] as String?) ?? 'Sem título',
      autor: autor,
      ano: yearMatch == null ? 0 : int.parse(yearMatch.group(0)!),
      genero: _pickGenre(subjects),
      sinopse: '',
      coverUrl: coverId == null ? null : _coverUrl(coverId),
    );
  }
}
