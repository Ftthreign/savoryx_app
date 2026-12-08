import 'package:equatable/equatable.dart';
import 'package:savoryx/core/utils/financial_math.dart';

/// Direction of a parsed local bank/QRIS notification transaction.
enum ParsedBankTxType {
  expense,
  income;

  String get apiValue => switch (this) {
        ParsedBankTxType.expense => 'EXPENSE',
        ParsedBankTxType.income => 'INCOME',
      };
}

/// Immutable transaction draft extracted completely offline from an Android notification.
class ParsedBankNotification extends Equatable {
  const ParsedBankNotification({
    required this.amountMinorUnits,
    required this.merchantName,
    required this.transactionType,
    required this.sourceBankLabel,
    required this.sourcePackage,
    required this.occurredAt,
    required this.rawText,
  });

  final int amountMinorUnits;
  final String merchantName;
  final ParsedBankTxType transactionType;
  final String sourceBankLabel;
  final String sourcePackage;
  final DateTime occurredAt;
  final String rawText;

  @override
  List<Object?> get props => <Object?>[
        amountMinorUnits,
        merchantName,
        transactionType,
        sourceBankLabel,
        sourcePackage,
        occurredAt,
        rawText,
      ];
}

class _BankPatternRule {
  _BankPatternRule({
    required String pattern,
    required this.transactionType,
    this.defaultMerchant = 'Merchant QRIS',
  }) : regex = RegExp(pattern, caseSensitive: false);

  final RegExp regex;
  final ParsedBankTxType transactionType;
  final String defaultMerchant;
}

/// Pure Dart offline parser converting Indonesian banking & QRIS notifications
/// into deterministic minor-unit integer transactions without cloud/LLM calls.
abstract final class BankRegexParser {
  static const Map<String, String> _packageLabels = <String, String>{
    'com.bca': 'BCA',
    'id.co.bca.blu': 'blu by BCA',
    'id.bmri.livin': 'Mandiri Livin',
    'id.co.bri.brimo': 'BRImo',
    'src.com.bni': 'BNI',
    'com.gojek.app': 'GoPay',
    'com.gopay.app': 'GoPay',
    'ovo.id': 'OVO',
    'com.shopee.id': 'ShopeePay',
    'id.dana': 'DANA',
  };

  /// Rejects OTPs, promotional pushes, failed attempts, and non-monetary alerts.
  static final RegExp _noisePattern = RegExp(
    r'\b(otp|kode\s+verifikasi|rahasia|jangan\s+berikan|promo|diskon|cashback\s+hingga|voucher|gagal|dibatalkan|kadaluarsa|expired|failed)\b',
    caseSensitive: false,
  );

  static final RegExp _trailingClauseCleanup = RegExp(
    r'\s+(?:berhasil|sukses|telah\s+berhasil|pakai\s+\w+|via\s+\w+|dengan\s+\w+|pada\s+\d{1,2}[/-]\d{1,2}(?:[/-]\d{2,4})?.*|\d{1,2}:\d{2}.*)$',
    caseSensitive: false,
  );

  static final RegExp _whitespaceCleanup = RegExp(r'\s+');

  /// Ordered pattern rules evaluated sequentially (compiled once at startup).
  static final List<_BankPatternRule> _rules = <_BankPatternRule>[
    // 1. Income / Funds Received templates (Mandiri, BCA, GoPay, DANA, BRImo)
    _BankPatternRule(
      pattern:
          r'(?:uang\s+masuk|dana\s+masuk|transfer\s+masuk|kamu\s+dapat|kamu\s+menerima|saldo\s+\w+\s+masuk).*?(?:Rp\.?|IDR)\s*(?<amount>[0-9][0-9.,]*)(?:\s+(?:dari|oleh)\s+(?<merchant>.+))?',
      transactionType: ParsedBankTxType.income,
      defaultMerchant: 'Transfer Masuk',
    ),
    // 2. BCA m-Transfer to recipient
    _BankPatternRule(
      pattern:
          r'm-?transfer\s+berhasil\s+ke\s+(?<merchant>.+?)\s+(?:sebesar\s+)?(?:Rp\.?|IDR)\s*(?<amount>[0-9][0-9.,]*)',
      transactionType: ParsedBankTxType.expense,
      defaultMerchant: 'Transfer BCA',
    ),
    // 3. Amount-before-merchant QRIS / E-Wallet / Debit payments
    _BankPatternRule(
      pattern:
          r'(?:berhasil\s+bayar|pembayaran|pembelian|transaksi(?:\s+(?:qris|debit\s+bca|brimo|livin|bni))?|kamu\s+baru\s+saja\s+bayar|bayar)\s+(?:qris|shopeepay|gopay|ovo|dana)?\s*(?:berhasil\s+)?(?:sebesar\s+)?(?:Rp\.?|IDR)\s*(?<amount>[0-9][0-9.,]*)\s+(?:di|ke|pada)\s+(?<merchant>.+)',
      transactionType: ParsedBankTxType.expense,
    ),
    // 4. Merchant-before-amount payments (e.g., OVO "Pembayaran di Kopi Kenangan sebesar Rp25.000 berhasil")
    _BankPatternRule(
      pattern:
          r'(?:pembayaran|pembelian|transaksi)\s+(?:di|ke|pada)\s+(?<merchant>.+?)\s+(?:sebesar\s+)?(?:Rp\.?|IDR)\s*(?<amount>[0-9][0-9.,]*)',
      transactionType: ParsedBankTxType.expense,
    ),
    // 5. Outgoing bank transfers (amount before recipient or recipient before amount)
    _BankPatternRule(
      pattern:
          r'transfer\s+(?:berhasil\s+)?(?:sebesar\s+)?(?:Rp\.?|IDR)\s*(?<amount>[0-9][0-9.,]*)\s+ke\s+(?<merchant>.+)',
      transactionType: ParsedBankTxType.expense,
      defaultMerchant: 'Transfer Keluar',
    ),
    _BankPatternRule(
      pattern:
          r'transfer\s+(?:berhasil\s+)?ke\s+(?<merchant>.+?)\s+(?:sebesar\s+)?(?:Rp\.?|IDR)\s*(?<amount>[0-9][0-9.,]*)',
      transactionType: ParsedBankTxType.expense,
      defaultMerchant: 'Transfer Keluar',
    ),
    // 6. Confirmed QRIS/Payment without explicit merchant preposition
    _BankPatternRule(
      pattern:
          r'(?:berhasil|sukses).*?(?:qris|pembayaran|bayar)\s+(?:di|ke\s+)?(?<merchant>[A-Za-z0-9\s\-&/\.]+?)?\s*(?:sebesar\s+)?(?:Rp\.?|IDR)\s*(?<amount>[0-9][0-9.,]*)',
      transactionType: ParsedBankTxType.expense,
    ),
  ];

  /// Maps an Android package identifier to a friendly bank or e-wallet name.
  static String resolveBankLabel(String packageName) {
    return _packageLabels[packageName.trim()] ?? 'Bank / E-Wallet';
  }

  /// Attempts to parse an offline notification payload into [ParsedBankNotification].
  /// Returns null when the text is promotional, an OTP, failed, or unrecognized.
  static ParsedBankNotification? parse({
    required String packageName,
    String title = '',
    required String text,
    DateTime? occurredAt,
  }) {
    final String normalizedPkg = packageName.trim();
    final String rawCombined =
        title.trim().isEmpty ? text.trim() : '${title.trim()} ${text.trim()}';
    final String combined = rawCombined.replaceAll(_whitespaceCleanup, ' ').trim();

    if (combined.isEmpty || _noisePattern.hasMatch(combined)) {
      return null;
    }

    for (final _BankPatternRule rule in _rules) {
      final RegExpMatch? match = rule.regex.firstMatch(combined);
      if (match == null) {
        continue;
      }

      final String? rawAmount = match.namedGroup('amount');
      if (rawAmount == null || rawAmount.trim().isEmpty) {
        continue;
      }

      final int amountMinorUnits = parseRupiahMinorUnits(rawAmount);
      if (amountMinorUnits <= 0) {
        continue;
      }

      final String rawMerchant = match.namedGroup('merchant') ?? '';
      final String merchant = _cleanMerchant(rawMerchant, rule.defaultMerchant);

      return ParsedBankNotification(
        amountMinorUnits: amountMinorUnits,
        merchantName: merchant,
        transactionType: rule.transactionType,
        sourceBankLabel: resolveBankLabel(normalizedPkg),
        sourcePackage: normalizedPkg,
        occurredAt: (occurredAt ?? DateTime.now()).toUtc(),
        rawText: combined,
      );
    }

    return null;
  }

  /// Parses Indonesian Rupiah string cleanly into pure integer minor units without floats.
  static int parseRupiahMinorUnits(String rawAmount) {
    // Trim trailing dot/comma left at sentence end (e.g. "Rp50.000.")
    final String cleaned =
        rawAmount.trim().replaceAll(RegExp(r'[.,]+$'), '');
    if (cleaned.isEmpty) {
      return 0;
    }
    return FinancialMath.parseCurrencyToMinorUnits(cleaned, decimalPlaces: 0);
  }

  static String _cleanMerchant(String raw, String fallback) {
    String merchant = raw.trim();
    if (merchant.isEmpty) {
      return fallback;
    }

    // Strip trailing status phrases, timestamps, or payment source tails repeatedly.
    String prev;
    do {
      prev = merchant;
      merchant = merchant.replaceAll(_trailingClauseCleanup, '').trim();
    } while (merchant != prev);

    merchant = merchant.replaceAll(RegExp(r'^[-:.,\s]+|[-:.,!\s]+$'), '').trim();
    if (merchant.isEmpty) {
      return fallback;
    }
    if (merchant.length > 80) {
      return merchant.substring(0, 80).trim();
    }
    return merchant;
  }
}
