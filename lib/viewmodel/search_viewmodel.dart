import 'package:flutter/material.dart';

import '../models/livro_log.dart';
import '../repositories/livro_repository_mock.dart';

class SearchViewModel extends ChangeNotifier {
  final BookRepository _bookRepository;

  SearchViewModel({required this._bookRepository});

  bool isLoading = false;
  String? errorMessage;
  List<LivroLog> results = [];
  String query = '';

  int _seq = 0;

  Future<void> search(String value) async {
    final seq = ++_seq;
    query = value;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    if (value.trim().isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (seq != _seq) return; // o usuário digitou mais
    }

    try {
      final found = await _bookRepository.searchBooks(value);
      if (seq != _seq) return;
      results = found;
    } catch (_) {
      if (seq != _seq) return;
      errorMessage = 'Erro ao buscar livros.';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadAll() => search('');
}
