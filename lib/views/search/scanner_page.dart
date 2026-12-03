import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../utils/isbn.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.ean13],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _handled = false;
  bool _paused = false;
  String? _notice;
  Timer? _noticeTimer;

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled || _paused || !mounted) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final isbn = normalizeIsbn(raw);
      if (isbn != null) {
        _handled = true;
        HapticFeedback.mediumImpact();
        Navigator.of(context).pop(isbn);
        return;
      }
    }
    _showNotice('Esse código não parece ser de um livro (ISBN).');
  }

  void _showNotice(String message) {
    setState(() => _notice = message);
    _noticeTimer?.cancel();
    _noticeTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _notice = null);
    });
  }

  Future<void> _enterManually() async {
    _paused = true;
    final isbn = await showDialog<String>(
      context: context,
      builder: (_) => const _IsbnDialog(),
    );
    _paused = false;
    if (isbn != null && mounted) {
      _handled = true;
      Navigator.of(context).pop(isbn);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Escanear livro'),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              if (state.torchState == TorchState.unavailable) {
                return const SizedBox.shrink();
              }
              final on = state.torchState == TorchState.on;
              return IconButton(
                tooltip: on ? 'Desligar lanterna' : 'Ligar lanterna',
                icon: Icon(on ? Icons.flash_on : Icons.flash_off),
                onPressed: _controller.toggleTorch,
              );
            },
          ),
        ],
      ),
      body: ValueListenableBuilder<MobileScannerState>(
        valueListenable: _controller,
        builder: (context, state, _) {
          final error = state.error;
          if (error != null) {
            debugPrint('Erro no scanner: $error');
            return _ScannerError(
              permissionDenied:
                  error.errorCode == MobileScannerErrorCode.permissionDenied,
              onManual: _enterManually,
            );
          }
          return Stack(
            fit: StackFit.expand,
            children: [
              MobileScanner(controller: _controller, onDetect: _onDetect),
              Center(
                child: Container(
                  width: 300,
                  height: 160,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _notice ??
                              'Aponte para o código de barras do livro '
                                  '(o que começa com 978 ou 979).',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            shadows: [Shadow(blurRadius: 4)],
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _enterManually,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                          ),
                          icon: const Icon(Icons.keyboard),
                          label: const Text('Digitar ISBN'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ScannerError extends StatelessWidget {
  final bool permissionDenied;
  final VoidCallback onManual;

  const _ScannerError({required this.permissionDenied, required this.onManual});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography, color: Colors.white70, size: 56),
            const SizedBox(height: 16),
            Text(
              permissionDenied
                  ? 'A permissão da câmera foi negada. Ative-a nas '
                        'configurações do aparelho ou digite o ISBN.'
                  : 'Não foi possível abrir a câmera. Você pode digitar o ISBN.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onManual,
              icon: const Icon(Icons.keyboard),
              label: const Text('Digitar ISBN'),
            ),
          ],
        ),
      ),
    );
  }
}

class _IsbnDialog extends StatefulWidget {
  const _IsbnDialog();

  @override
  State<_IsbnDialog> createState() => _IsbnDialogState();
}

class _IsbnDialogState extends State<_IsbnDialog> {
  final _input = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    final isbn = normalizeIsbn(_input.text);
    if (isbn == null) {
      setState(() => _error = 'ISBN inválido. Use 10 ou 13 dígitos.');
      return;
    }
    Navigator.of(context).pop(isbn);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Digitar ISBN'),
      content: TextField(
        controller: _input,
        autofocus: true,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9xX\- ]')),
        ],
        decoration: InputDecoration(hintText: '978-85-...', errorText: _error),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Buscar')),
      ],
    );
  }
}
