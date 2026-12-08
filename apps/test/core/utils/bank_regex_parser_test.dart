import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/bank_regex_parser.dart';

void main() {
  final DateTime fixedTime = DateTime.utc(2026, 12, 8, 10, 30);

  group('BankRegexParser Indonesian banking & QRIS templates', () {
    test('01. BCA m-Transfer outgoing', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.bca',
        text: 'm-Transfer BERHASIL ke BUDI SANTOSO Rp 250.000',
        occurredAt: fixedTime,
      );
      expect(parsed, isNotNull);
      expect(parsed?.amountMinorUnits, 250000);
      expect(parsed?.merchantName, 'BUDI SANTOSO');
      expect(parsed?.transactionType, ParsedBankTxType.expense);
      expect(parsed?.sourceBankLabel, 'BCA');
    });

    test('02. BCA QRIS payment with Rp attached', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.bca',
        text: 'Pembayaran QRIS Rp45.000 di WARUNG NASI PADANG',
      );
      expect(parsed?.amountMinorUnits, 45000);
      expect(parsed?.merchantName, 'WARUNG NASI PADANG');
      expect(parsed?.transactionType, ParsedBankTxType.expense);
    });

    test('03. BCA Debit transaction notification', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.bca',
        text: 'Transaksi Debit BCA sebesar Rp 1.250.000 di IKEA ALAM SUTERA berhasil',
      );
      expect(parsed?.amountMinorUnits, 1250000);
      expect(parsed?.merchantName, 'IKEA ALAM SUTERA');
    });

    test('04. BCA incoming transfer (INCOME)', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.bca',
        text: 'Dana masuk sebesar Rp 3.500.000 dari PT SAVORYX NUSANTARA',
      );
      expect(parsed?.amountMinorUnits, 3500000);
      expect(parsed?.merchantName, 'PT SAVORYX NUSANTARA');
      expect(parsed?.transactionType, ParsedBankTxType.income);
    });

    test('05. blu by BCA Digital QRIS notification', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'id.co.bca.blu',
        title: 'QRIS Berhasil',
        text: 'Pembayaran QRIS sebesar Rp18.500 di LAWSON STATION',
      );
      expect(parsed?.amountMinorUnits, 18500);
      expect(parsed?.merchantName, 'LAWSON STATION');
      expect(parsed?.sourceBankLabel, 'blu by BCA');
    });

    test('06. Mandiri Livin QRIS with trailing ,00 decimals', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'id.bmri.livin',
        title: 'Transaksi QRIS Berhasil',
        text: 'Berhasil bayar QRIS Rp 45.500,00 di KOPI KENANGAN - GRAND INDONESIA',
      );
      expect(parsed?.amountMinorUnits, 45500);
      expect(parsed?.merchantName, 'KOPI KENANGAN - GRAND INDONESIA');
      expect(parsed?.sourceBankLabel, 'Mandiri Livin');
    });

    test('07. Mandiri Livin incoming transfer', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'id.bmri.livin',
        text: 'Uang masuk Rp 1.500.000,00 dari ANDI PRATAMA',
      );
      expect(parsed?.amountMinorUnits, 1500000);
      expect(parsed?.merchantName, 'ANDI PRATAMA');
      expect(parsed?.transactionType, ParsedBankTxType.income);
    });

    test('08. Mandiri Livin outgoing transfer', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'id.bmri.livin',
        text: 'Transfer Rp 750.000 ke SITI RAHMAWATI berhasil',
      );
      expect(parsed?.amountMinorUnits, 750000);
      expect(parsed?.merchantName, 'SITI RAHMAWATI');
      expect(parsed?.transactionType, ParsedBankTxType.expense);
    });

    test('09. BRImo QRIS payment with trailing date timestamp stripped', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'id.co.bri.brimo',
        text: 'Pembayaran QRIS Rp120.000 di INDOMARET POINT pada 08/12/2026 berhasil',
      );
      expect(parsed?.amountMinorUnits, 120000);
      expect(parsed?.merchantName, 'INDOMARET POINT');
      expect(parsed?.sourceBankLabel, 'BRImo');
    });

    test('10. BRImo outgoing transfer', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'id.co.bri.brimo',
        text: 'Transfer berhasil ke REZA PAHLEVI sebesar Rp 500.000',
      );
      expect(parsed?.amountMinorUnits, 500000);
      expect(parsed?.merchantName, 'REZA PAHLEVI');
    });

    test('11. BNI Mobile QRIS payment', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'src.com.bni',
        text: 'Pembelian QRIS sebesar Rp 32.000 pada BAKMI GM PLAZA SENAYAN',
      );
      expect(parsed?.amountMinorUnits, 32000);
      expect(parsed?.merchantName, 'BAKMI GM PLAZA SENAYAN');
      expect(parsed?.sourceBankLabel, 'BNI');
    });

    test('12. BNI outgoing transfer', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'src.com.bni',
        text: 'Transfer ke DEWI LESTARI sebesar Rp 425.000 berhasil',
      );
      expect(parsed?.amountMinorUnits, 425000);
      expect(parsed?.merchantName, 'DEWI LESTARI');
    });

    test('13. GoPay merchant payment', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.gojek.app',
        text: 'Pembayaran Rp28.000 ke GoFood - Ayam Geprek pak GoPay berhasil',
      );
      expect(parsed?.amountMinorUnits, 28000);
      expect(parsed?.merchantName, 'GoFood - Ayam Geprek pak GoPay');
      expect(parsed?.sourceBankLabel, 'GoPay');
    });

    test('14. Standalone GoPay app QRIS notification', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.gopay.app',
        text: 'Bayar QRIS Rp 55.000 di FAMILYMART SUDIRMAN pakai GoPay',
      );
      expect(parsed?.amountMinorUnits, 55000);
      expect(parsed?.merchantName, 'FAMILYMART SUDIRMAN');
    });

    test('15. GoPay incoming funds notification', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.gojek.app',
        text: 'Yeay! Kamu dapat Rp150.000 dari RINA WATI',
      );
      expect(parsed?.amountMinorUnits, 150000);
      expect(parsed?.merchantName, 'RINA WATI');
      expect(parsed?.transactionType, ParsedBankTxType.income);
    });

    test('16. OVO merchant-first notification', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'ovo.id',
        text: 'Pembayaran di Starbucks Reserve sebesar Rp65.000 berhasil',
      );
      expect(parsed?.amountMinorUnits, 65000);
      expect(parsed?.merchantName, 'Starbucks Reserve');
      expect(parsed?.sourceBankLabel, 'OVO');
    });

    test('17. OVO amount-first payment', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'ovo.id',
        text: 'Kamu baru saja bayar Rp 22.000 di Alfamart Kemang!',
      );
      expect(parsed?.amountMinorUnits, 22000);
      expect(parsed?.merchantName, 'Alfamart Kemang');
    });

    test('18. ShopeePay QRIS notification', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.shopee.id',
        text: 'Pembayaran ShopeePay Rp99.000 di UNIQLO INDONESIA berhasil',
      );
      expect(parsed?.amountMinorUnits, 99000);
      expect(parsed?.merchantName, 'UNIQLO INDONESIA');
      expect(parsed?.sourceBankLabel, 'ShopeePay');
    });

    test('19. ShopeePay general QRIS notification', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.shopee.id',
        text: 'Pembayaran QRIS berhasil sebesar Rp 14.000 ke TOKOPEDIA QRIS',
      );
      expect(parsed?.amountMinorUnits, 14000);
      expect(parsed?.merchantName, 'TOKOPEDIA QRIS');
    });

    test('20. DANA payment notification', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'id.dana',
        text: 'Kamu baru saja bayar Rp15.000 di PARKIR CENTRAL MALL',
      );
      expect(parsed?.amountMinorUnits, 15000);
      expect(parsed?.merchantName, 'PARKIR CENTRAL MALL');
      expect(parsed?.sourceBankLabel, 'DANA');
    });

    test('21. DANA incoming receive funds', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'id.dana',
        text: 'Kamu menerima Rp200.000 dari FAJAR HIDAYAT',
      );
      expect(parsed?.amountMinorUnits, 200000);
      expect(parsed?.merchantName, 'FAJAR HIDAYAT');
      expect(parsed?.transactionType, ParsedBankTxType.income);
    });

    test('22. Split title + body notification merges cleanly', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.bca',
        title: 'Pembayaran QRIS',
        text: 'Rp 35.000\n   di MIXUE ICE CREAM   ',
      );
      expect(parsed?.amountMinorUnits, 35000);
      expect(parsed?.merchantName, 'MIXUE ICE CREAM');
    });

    test('23. Handles IDR currency tag and comma thousands / .00 suffix', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'id.bmri.livin',
        text: 'Berhasil bayar QRIS IDR 1,250,000.00 di APPLE STORE',
      );
      expect(parsed?.amountMinorUnits, 1250000);
      expect(parsed?.merchantName, 'APPLE STORE');
    });

    test('24. Handles period immediately following Rupiah amount', () {
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'ovo.id',
        text: 'Pembayaran di KANTIN KARYAWAN sebesar Rp12.000.',
      );
      expect(parsed?.amountMinorUnits, 12000);
      expect(parsed?.merchantName, 'KANTIN KARYAWAN');
    });

    test('25. Truncates excessively long merchant names cleanly at 80 chars', () {
      final String longMerchant = 'WARUNG MAKAN SUPER PANJANG ${'A' * 90}';
      final ParsedBankNotification? parsed = BankRegexParser.parse(
        packageName: 'com.bca',
        text: 'Pembayaran QRIS Rp 10.000 di $longMerchant',
      );
      expect(parsed, isNotNull);
      expect(parsed?.merchantName.length, 80);
    });
  });

  group('BankRegexParser security & false-positive guards', () {
    test('26. Ignores OTP verification notifications', () {
      expect(
        BankRegexParser.parse(
          packageName: 'com.bca',
          text: 'Kode OTP transaksi sebesar Rp 500.000 adalah 123456. Jangan berikan ke siapapun.',
        ),
        isNull,
      );
    });

    test('27. Ignores promo / cashback / voucher advertisements', () {
      expect(
        BankRegexParser.parse(
          packageName: 'com.gopay.app',
          text: 'Promo GoPay! Bayar QRIS Rp 20.000 dapat cashback hingga Rp 50.000!',
        ),
        isNull,
      );
      expect(
        BankRegexParser.parse(
          packageName: 'ovo.id',
          text: 'Diskon voucher makan Rp 30.000 di KFC hari ini!',
        ),
        isNull,
      );
    });

    test('28. Ignores failed, cancelled, zero-amount, or blank notifications', () {
      expect(
        BankRegexParser.parse(
          packageName: 'id.bmri.livin',
          text: 'Pembayaran QRIS Rp 45.000 di CAFE X gagal diproses.',
        ),
        isNull,
      );
      expect(
        BankRegexParser.parse(
          packageName: 'id.dana',
          text: 'Kamu baru saja bayar Rp0 di TEST MERCHANT',
        ),
        isNull,
      );
      expect(
        BankRegexParser.parse(
          packageName: 'com.bca',
          text: '   ',
        ),
        isNull,
      );
    });
  });
}
