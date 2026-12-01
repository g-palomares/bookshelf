import 'package:flutter/material.dart';

import '../models/livro_log.dart';
import '../models/review.dart';
import '../repositories/livro_repository_mock.dart';
import '../repositories/review_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final BookRepository bookRepository;
  final ReviewRepository _reviewRepository;

  HomeViewModel({
    required this.bookRepository,
    required ReviewRepository reviewRepository,
  }) : _reviewRepository = reviewRepository;

  bool isLoading = false;
  String? errorMessage;
  List<LivroLog> featuredBooks = [];
  List<Review> recentActivity = [];

  Map<String, LivroLog> recentBooks = {};

  Future<void> load(String userId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      featuredBooks = await bookRepository.getAllBooks();
      recentActivity = userId.isEmpty
          ? []
          : await _reviewRepository.getReviewsByUser(userId);
    } catch (_) {
      errorMessage = 'Nao foi possivel carregar o feed.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
    await _loadRecentBooks();
  }

  Future<void> _loadRecentBooks() async {
    final ids = recentActivity.take(5).map((r) => r.livroId).toSet();
    final entries = await Future.wait(
      ids.map((id) async {
        try {
          return MapEntry(id, await bookRepository.getBookById(id));
        } catch (_) {
          return MapEntry<String, LivroLog?>(id, null);
        }
      }),
    );
    recentBooks = {
      for (final e in entries)
        if (e.value != null) e.key: e.value!,
    };
    notifyListeners();
  }

  void reset() {
    featuredBooks = [];
    recentActivity = [];
    errorMessage = null;
    recentBooks = {};
    isLoading = false;
    notifyListeners();
  }
}
