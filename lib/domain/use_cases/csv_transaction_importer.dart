import 'package:csv/csv.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:uuid/uuid.dart';

/// Pemetaan indeks kolom CSV (0-based; `null` berarti kolom opsional tidak ada).
class CsvColumnMapping {
  const CsvColumnMapping({
    required this.dateIndex,
    required this.amountIndex,
    this.descriptionIndex,
    this.categoryIndex,
    this.typeIndex,
    this.walletIndex,
  });

  final int dateIndex;
  final int amountIndex;
  final int? descriptionIndex;
  final int? categoryIndex;
  final int? typeIndex;
  final int? walletIndex;

  CsvColumnMapping copyWith({
    int? dateIndex,
    int? amountIndex,
    Object? descriptionIndex = _unset,
    Object? categoryIndex = _unset,
    Object? typeIndex = _unset,
    Object? walletIndex = _unset,
  }) {
    return CsvColumnMapping(
      dateIndex: dateIndex ?? this.dateIndex,
      amountIndex: amountIndex ?? this.amountIndex,
      descriptionIndex: descriptionIndex == _unset
          ? this.descriptionIndex
          : descriptionIndex as int?,
      categoryIndex: categoryIndex == _unset
          ? this.categoryIndex
          : categoryIndex as int?,
      typeIndex: typeIndex == _unset ? this.typeIndex : typeIndex as int?,
      walletIndex: walletIndex == _unset
          ? this.walletIndex
          : walletIndex as int?,
    );
  }

  static const Object _unset = Object();
}

class CsvImportRowError {
  const CsvImportRowError({required this.rowNumber, required this.reason});

  /// Nomor baris berbasis 1 seperti yang dilihat pengguna (header = baris 1).
  final int rowNumber;
  final String reason;
}

class CsvParsedTransaction {
  const CsvParsedTransaction({
    required this.date,
    required this.amount,
    required this.type,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.walletId,
    required this.walletName,
  });

  final DateTime date;
  final double amount;
  final TransactionType type;
  final String description;
  final int categoryId;
  final String categoryName;
  final String walletId;
  final String walletName;
}

class CsvParseResult {
  const CsvParseResult({
    required this.headers,
    required this.rawRows,
    required this.mapping,
    required this.validItems,
    required this.errors,
  });

  final List<String> headers;
  final List<List<String>> rawRows;
  final CsvColumnMapping mapping;
  final List<CsvParsedTransaction> validItems;
  final List<CsvImportRowError> errors;

  double get totalIncome => validItems
      .where((item) => item.type == TransactionType.income)
      .fold<double>(0, (sum, item) => sum + item.amount);

  double get totalExpense => validItems
      .where((item) => item.type == TransactionType.expense)
      .fold<double>(0, (sum, item) => sum + item.amount);
}

/// Parser murni Dart untuk mengimpor transaksi dari file CSV (Duwitku maupun aplikasi lain).
class CsvTransactionImporter {
  const CsvTransactionImporter._();

  static const Uuid _uuid = Uuid();

  static String detectDelimiter(String firstLine) {
    final commas = ','.allMatches(firstLine).length;
    final semicolons = ';'.allMatches(firstLine).length;
    final tabs = '\t'.allMatches(firstLine).length;
    if (semicolons > commas && semicolons >= tabs) return ';';
    if (tabs > commas && tabs > semicolons) return '\t';
    return ',';
  }

  static CsvColumnMapping detectMapping(List<String> headers) {
    int? findIndex(List<String> keywords) {
      for (var i = 0; i < headers.length; i++) {
        final lower = headers[i].trim().toLowerCase();
        for (final keyword in keywords) {
          if (lower == keyword || lower.contains(keyword)) {
            return i;
          }
        }
      }
      return null;
    }

    final dateIndex =
        findIndex(const ['tanggal', 'date', 'waktu', 'time']) ?? 0;
    final amountIndex =
        findIndex(const ['jumlah', 'nominal', 'amount', 'total', 'nilai']) ??
        (headers.length > 4
            ? 4
            : (headers.length > 1 ? headers.length - 1 : 0));
    final categoryIndex = findIndex(const ['kategori', 'category']);
    final descriptionIndex = findIndex(const [
      'deskripsi',
      'catatan',
      'keterangan',
      'description',
      'note',
      'memo',
      'title',
      'judul',
    ]);
    final typeIndex = findIndex(const ['tipe', 'jenis', 'type', 'arus']);
    final walletIndex = findIndex(const [
      'dompet',
      'wallet',
      'akun',
      'account',
      'sumber',
    ]);

    return CsvColumnMapping(
      dateIndex: dateIndex.clamp(0, headers.isEmpty ? 0 : headers.length - 1),
      amountIndex: amountIndex.clamp(
        0,
        headers.isEmpty ? 0 : headers.length - 1,
      ),
      descriptionIndex: descriptionIndex,
      categoryIndex: categoryIndex,
      typeIndex: typeIndex,
      walletIndex: walletIndex,
    );
  }

  static CsvParseResult parseCsv({
    required String rawContent,
    required List<Category> categories,
    required List<Wallet> activeWallets,
    required String defaultWalletId,
    int? fallbackExpenseCategoryId,
    int? fallbackIncomeCategoryId,
    CsvColumnMapping? customMapping,
  }) {
    final cleaned = rawContent
        .replaceFirst('\uFEFF', '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim();

    if (cleaned.isEmpty) {
      return const CsvParseResult(
        headers: [],
        rawRows: [],
        mapping: CsvColumnMapping(dateIndex: 0, amountIndex: 0),
        validItems: [],
        errors: [CsvImportRowError(rowNumber: 1, reason: 'File CSV kosong.')],
      );
    }

    final firstLine = cleaned.split('\n').first;
    final delimiter = detectDelimiter(firstLine);
    final rows = CsvToListConverter(
      fieldDelimiter: delimiter,
      eol: '\n',
      shouldParseNumbers: false,
    ).convert(cleaned);

    if (rows.length < 2) {
      final headers = rows.isEmpty
          ? const <String>[]
          : rows.first.map((cell) => cell.toString().trim()).toList();
      return CsvParseResult(
        headers: headers,
        rawRows: const [],
        mapping: customMapping ?? detectMapping(headers),
        validItems: const [],
        errors: const [
          CsvImportRowError(
            rowNumber: 2,
            reason:
                'CSV harus memiliki minimal 1 baris header dan 1 baris data.',
          ),
        ],
      );
    }

    final headers = rows.first.map((cell) => cell.toString().trim()).toList();
    final mapping = customMapping ?? detectMapping(headers);
    final dataRows = rows
        .skip(1)
        .map((row) => row.map((cell) => cell.toString().trim()).toList())
        .toList();

    final walletById = {for (final w in activeWallets) w.id: w};
    final walletByName = {
      for (final w in activeWallets) w.name.trim().toLowerCase(): w,
    };
    final defaultWallet =
        walletById[defaultWalletId] ??
        (activeWallets.isNotEmpty ? activeWallets.first : null);

    final validItems = <CsvParsedTransaction>[];
    final errors = <CsvImportRowError>[];

    for (var i = 0; i < dataRows.length; i++) {
      final row = dataRows[i];
      final rowNumber = i + 2;
      if (row.every((cell) => cell.isEmpty)) continue;

      String cellAt(int? index) {
        if (index == null || index < 0 || index >= row.length) return '';
        return row[index].trim();
      }

      final rawDate = cellAt(mapping.dateIndex);
      final parsedDate = parseDate(rawDate);
      if (parsedDate == null) {
        errors.add(
          CsvImportRowError(
            rowNumber: rowNumber,
            reason: 'Format tanggal tidak valid: "$rawDate".',
          ),
        );
        continue;
      }

      final rawAmount = cellAt(mapping.amountIndex);
      final amountInfo = parseAmount(rawAmount);
      if (amountInfo == null || amountInfo.value <= 0) {
        errors.add(
          CsvImportRowError(
            rowNumber: rowNumber,
            reason: 'Nominal tidak valid atau ≤ 0: "$rawAmount".',
          ),
        );
        continue;
      }

      final rawType = cellAt(mapping.typeIndex);
      final type = parseType(
        rawType,
        isNegative: amountInfo.isNegative,
        isExplicitPositive: amountInfo.isExplicitPositive,
      );

      final rawCategory = cellAt(mapping.categoryIndex);
      final matchedCategory = _resolveCategory(
        rawCategory: rawCategory,
        type: type,
        categories: categories,
        fallbackExpenseCategoryId: fallbackExpenseCategoryId,
        fallbackIncomeCategoryId: fallbackIncomeCategoryId,
      );
      if (matchedCategory == null) {
        errors.add(
          CsvImportRowError(
            rowNumber: rowNumber,
            reason: 'Tidak ditemukan kategori sesuai tipe ${type.name}.',
          ),
        );
        continue;
      }

      final rawWallet = cellAt(mapping.walletIndex);
      final matchedWallet =
          walletByName[rawWallet.toLowerCase()] ?? defaultWallet;
      if (matchedWallet == null) {
        errors.add(
          CsvImportRowError(
            rowNumber: rowNumber,
            reason: 'Tidak ada dompet aktif untuk menyimpan transaksi.',
          ),
        );
        continue;
      }

      final rawDescription = cellAt(mapping.descriptionIndex);
      validItems.add(
        CsvParsedTransaction(
          date: parsedDate,
          amount: amountInfo.value,
          type: type,
          description: rawDescription.isNotEmpty
              ? rawDescription
              : matchedCategory.name,
          categoryId: matchedCategory.id,
          categoryName: matchedCategory.name,
          walletId: matchedWallet.id,
          walletName: matchedWallet.name,
        ),
      );
    }

    return CsvParseResult(
      headers: headers,
      rawRows: dataRows,
      mapping: mapping,
      validItems: validItems,
      errors: errors,
    );
  }

  static List<Transaction> toTransactions(
    List<CsvParsedTransaction> items, {
    required String userId,
  }) {
    return items
        .map(
          (item) => Transaction(
            id: _uuid.v4(),
            userId: userId,
            categoryId: item.categoryId,
            amount: item.amount,
            transactionDate: item.date,
            type: item.type,
            description: item.description,
            sourceType: SourceType.app,
            walletId: item.walletId,
          ),
        )
        .toList();
  }

  static DateTime? parseDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;

    final isoAttempt = DateTime.tryParse(value);
    if (isoAttempt != null) return isoAttempt;

    final isoSpaceMatch = RegExp(
      r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
    ).firstMatch(value);
    if (isoSpaceMatch != null) {
      return DateTime(
        int.parse(isoSpaceMatch.group(1)!),
        int.parse(isoSpaceMatch.group(2)!),
        int.parse(isoSpaceMatch.group(3)!),
        int.tryParse(isoSpaceMatch.group(4) ?? '') ?? 12,
        int.tryParse(isoSpaceMatch.group(5) ?? '') ?? 0,
        int.tryParse(isoSpaceMatch.group(6) ?? '') ?? 0,
      );
    }

    final dmyMatch = RegExp(
      r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
    ).firstMatch(value);
    if (dmyMatch != null) {
      final day = int.parse(dmyMatch.group(1)!);
      final month = int.parse(dmyMatch.group(2)!);
      final year = int.parse(dmyMatch.group(3)!);
      if (month < 1 || month > 12 || day < 1 || day > 31) return null;
      return DateTime(
        year,
        month,
        day,
        int.tryParse(dmyMatch.group(4) ?? '') ?? 12,
        int.tryParse(dmyMatch.group(5) ?? '') ?? 0,
        int.tryParse(dmyMatch.group(6) ?? '') ?? 0,
      );
    }

    return null;
  }

  static ({double value, bool isNegative, bool isExplicitPositive})?
  parseAmount(String raw) {
    var text = raw.trim();
    if (text.isEmpty) return null;

    var isNegative = false;
    var isExplicitPositive = false;
    if (text.startsWith('(') && text.endsWith(')')) {
      isNegative = true;
      text = text.substring(1, text.length - 1).trim();
    }
    if (text.startsWith('-')) {
      isNegative = true;
      text = text.substring(1).trim();
    } else if (text.startsWith('+')) {
      isExplicitPositive = true;
      text = text.substring(1).trim();
    }

    text = text.replaceAll(RegExp(r'[Rr][Pp]\.?'), '').replaceAll(' ', '');
    text = text.replaceAll(RegExp(r'[^0-9.,]'), '');
    if (text.isEmpty) return null;

    final lastDot = text.lastIndexOf('.');
    final lastComma = text.lastIndexOf(',');
    String normalized;

    if (lastDot != -1 && lastComma != -1) {
      if (lastComma > lastDot) {
        normalized = text.replaceAll('.', '').replaceAll(',', '.');
      } else {
        normalized = text.replaceAll(',', '');
      }
    } else if (lastComma != -1) {
      final decimals = text.length - lastComma - 1;
      final commaCount = ','.allMatches(text).length;
      normalized = (commaCount > 1 || decimals == 3)
          ? text.replaceAll(',', '')
          : text.replaceAll(',', '.');
    } else if (lastDot != -1) {
      final decimals = text.length - lastDot - 1;
      final dotCount = '.'.allMatches(text).length;
      normalized = (dotCount > 1 || decimals == 3)
          ? text.replaceAll('.', '')
          : text;
    } else {
      normalized = text;
    }

    final parsed = double.tryParse(normalized);
    if (parsed == null) return null;
    return (
      value: parsed.abs(),
      isNegative: isNegative,
      isExplicitPositive: isExplicitPositive,
    );
  }

  static TransactionType parseType(
    String raw, {
    required bool isNegative,
    bool isExplicitPositive = false,
  }) {
    final lower = raw.trim().toLowerCase();
    if (lower.isNotEmpty) {
      if (const [
            'income',
            'pemasukan',
            'masuk',
            'credit',
            'kredit',
            '+',
          ].any(lower.contains) ||
          lower == 'in') {
        return TransactionType.income;
      }
      if (const [
            'expense',
            'pengeluaran',
            'keluar',
            'debit',
            '-',
          ].any(lower.contains) ||
          lower == 'out') {
        return TransactionType.expense;
      }
    }
    if (isExplicitPositive && !isNegative) return TransactionType.income;
    return TransactionType.expense;
  }

  static Category? _resolveCategory({
    required String rawCategory,
    required TransactionType type,
    required List<Category> categories,
    int? fallbackExpenseCategoryId,
    int? fallbackIncomeCategoryId,
  }) {
    final matchingType = categories
        .where((c) => c.type.name == type.name)
        .toList();
    if (matchingType.isEmpty) return null;

    if (rawCategory.isNotEmpty) {
      final lower = rawCategory.toLowerCase();
      final exact = matchingType
          .where((c) => c.name.trim().toLowerCase() == lower)
          .firstOrNull;
      if (exact != null) return exact;

      final partial = matchingType
          .where(
            (c) =>
                c.name.trim().toLowerCase().contains(lower) ||
                lower.contains(c.name.trim().toLowerCase()),
          )
          .firstOrNull;
      if (partial != null) return partial;
    }

    final fallbackId = type == TransactionType.income
        ? fallbackIncomeCategoryId
        : fallbackExpenseCategoryId;
    if (fallbackId != null) {
      final fallback = matchingType
          .where((c) => c.id == fallbackId)
          .firstOrNull;
      if (fallback != null) return fallback;
    }

    return matchingType.first;
  }
}
