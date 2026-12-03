String? normalizeIsbn(String raw) {
  final s = raw.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

  if (RegExp(r'^\d{13}$').hasMatch(s)) {
    final isBookland = s.startsWith('978') || s.startsWith('979');
    return isBookland && _isValidIsbn13(s) ? s : null;
  }
  if (RegExp(r'^\d{9}[\dX]$').hasMatch(s) && _isValidIsbn10(s)) {
    return _isbn10To13(s);
  }
  return null;
}

bool _isValidIsbn13(String s) {
  var sum = 0;
  for (var i = 0; i < 13; i++) {
    sum += int.parse(s[i]) * (i.isEven ? 1 : 3);
  }
  return sum % 10 == 0;
}

bool _isValidIsbn10(String s) {
  var sum = 0;
  for (var i = 0; i < 10; i++) {
    final value = s[i] == 'X' ? 10 : int.parse(s[i]);
    sum += value * (10 - i);
  }
  return sum % 11 == 0;
}

String _isbn10To13(String s) {
  final body = '978${s.substring(0, 9)}';
  var sum = 0;
  for (var i = 0; i < 12; i++) {
    sum += int.parse(body[i]) * (i.isEven ? 1 : 3);
  }
  final check = (10 - sum % 10) % 10;
  return '$body$check';
}
