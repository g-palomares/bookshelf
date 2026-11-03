import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'repositories/auth_repository.dart';
import 'repositories/livro_repository_mock.dart';
import 'repositories/review_repository.dart';
import 'viewmodel/auth_viewmodel.dart';
import 'viewmodel/diary_viewmodel.dart';
import 'viewmodel/home_viewmodel.dart';
import 'viewmodel/profile_viewmodel.dart';
import 'viewmodel/search_viewmodel.dart';

import 'views/auth/auth_gate.dart';

import 'repositories/open_library_book_repository.dart';

import 'package:firebase_core/firebase_core.dart';

import 'repositories/firestore_review_repository.dart';
import 'repositories/firebase_auth_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>(create: (_) => FirebaseAuthRepository()),
        Provider<ReviewRepository>(create: (_) => FirestoreReviewRepository()),
        Provider<BookRepository>(create: (_) => OpenLibraryBookRepository()),
        Provider<BookRepository>(create: (_) => InMemoryBookRepository()),

        ChangeNotifierProvider<HomeViewModel>(
          create: (c) => HomeViewModel(
            bookRepository: c.read<BookRepository>(),
            reviewRepository: c.read<ReviewRepository>(),
          ),
        ),
        ChangeNotifierProvider<SearchViewModel>(
          create: (c) =>
              SearchViewModel(bookRepository: c.read<BookRepository>()),
        ),
        ChangeNotifierProvider<DiaryViewModel>(
          create: (c) => DiaryViewModel(
            bookRepository: c.read<BookRepository>(),
            reviewRepository: c.read<ReviewRepository>(),
          ),
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (c) =>
              ProfileViewModel(reviewRepository: c.read<ReviewRepository>()),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          lazy: false,
          create: (c) => AuthViewModel(
            authRepository: c.read<AuthRepository>(),
            onSignedOut: () {
              c.read<HomeViewModel>().reset();
              c.read<DiaryViewModel>().reset();
              c.read<ProfileViewModel>().reset();
            },
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Bookshelf',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const AuthGate(),
      ),
    );
  }
}
