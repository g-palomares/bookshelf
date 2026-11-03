import 'package:flutter/material.dart';

import '../repositories/review_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  final ReviewRepository _reviewRepository;

  ProfileViewModel({required this._reviewRepository});

  bool isLoading = false;
  int totalLivrosLidos = 0;
  double mediaNotas = 0;
  String? errorMessage;

  Future<void> loadStats(String userId) async {
    if (userId.isEmpty) return;

    isLoading = true;
    notifyListeners();

    try {
      errorMessage = null;

      final reviews = await _reviewRepository.getReviewsByUser(userId);

      totalLivrosLidos = reviews.length;

      mediaNotas = reviews.isEmpty
          ? 0
          : reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                reviews.length;
    } catch (e) {
      debugPrint('Erro ao carregar estatísticas: $e');
      errorMessage = 'Não foi possível carregar as estatísticas.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    totalLivrosLidos = 0;
    mediaNotas = 0;
    errorMessage = null;
    isLoading = false;
    notifyListeners();
  }
}
