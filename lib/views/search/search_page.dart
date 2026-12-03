import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/search_viewmodel.dart';
import '../../widgets/book_cover.dart';
import '../book/book_detail_page.dart';

import 'package:flutter/foundation.dart';

import 'scanner_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchViewModel>().loadAll();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchVM = context.watch<SearchViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          onChanged: (value) => context.read<SearchViewModel>().search(value),
          style: const TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
          decoration: const InputDecoration(
            hintText: 'Buscar por titulo, autor ou genero...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_scannerSupported)
            IconButton(
              tooltip: 'Escanear código de barras (ISBN)',
              icon: const Icon(Icons.qr_code_scanner),
              onPressed: searchVM.isLookingUpIsbn ? null : _scan,
            ),
        ],
        bottom: searchVM.isLookingUpIsbn
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(minHeight: 3),
              )
            : null,
      ),

      body: searchVM.isLoading
          ? const Center(child: CircularProgressIndicator())
          : searchVM.errorMessage != null
          ? Center(child: Text(searchVM.errorMessage!))
          : searchVM.results.isEmpty
          ? const Center(child: Text('Nenhum livro encontrado.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: searchVM.results.length,
              itemBuilder: (context, index) {
                final book = searchVM.results[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: BookCover(book: book, width: 48, height: 68),
                    title: Text(book.titulo),
                    subtitle: Text(book.autorEAno),
                    trailing: Text(
                      book.genero,
                      style: const TextStyle(fontSize: 12),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BookDetailPage(bookId: book.id),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  bool get _scannerSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _scan() async {
    final isbn = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const ScannerPage()));
    if (isbn == null || !mounted) return;
    await _openByIsbn(isbn);
  }

  Future<void> _openByIsbn(String isbn) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final book = await context.read<SearchViewModel>().findByIsbn(isbn);
      if (!mounted) return;
      if (book == null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Nenhum livro encontrado para o ISBN $isbn.'),
            action: SnackBarAction(label: 'Escanear de novo', onPressed: _scan),
          ),
        );
        return;
      }
      navigator.push(
        MaterialPageRoute(builder: (_) => BookDetailPage(bookId: book.id)),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível consultar o livro. Verifique a conexão.',
          ),
        ),
      );
    }
  }
}
