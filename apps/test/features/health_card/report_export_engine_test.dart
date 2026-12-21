import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/health_card/data/datasources/report_export_engine.dart';
import 'package:savoryx/features/health_card/domain/entities/report_export_entity.dart';
import 'package:savoryx/features/health_card/domain/usecases/export_health_report_usecase.dart';
import 'package:savoryx/features/health_card/presentation/widgets/export_action_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.savoryx/export');
  final samplePng = Uint8List.fromList(const <int>[137, 80, 78, 71, 13, 10, 26, 10]);
  final sampleRgba = Uint8List(2 * 2 * 4)..fillRange(0, 16, 200);

  group('ReportExportEngine & ExportHealthReportUseCase Tests (Task #110)', () {
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('saves PNG report via MethodChannel and returns saved location',
        () async {
      String? invokedMethod;
      Map<Object?, Object?>? capturedArgs;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        invokedMethod = call.method;
        capturedArgs = call.arguments as Map<Object?, Object?>?;
        return 'Downloads/Savoryx/savoryx_health_card_2026-12.png';
      });

      const engine = ReportExportEngine.withChannel(channel);
      const useCase = ExportHealthReportUseCase(engine);

      final result = await useCase(
        ReportExportRequest(
          pngBytes: samplePng,
          rgbaBytes: sampleRgba,
          imageWidth: 2,
          imageHeight: 2,
          periodLabel: '2026-12',
          format: ReportExportFormat.png,
          action: ReportExportAction.save,
        ),
      );

      expect(invokedMethod, equals('saveFile'));
      expect(capturedArgs?['fileName'], equals('savoryx_health_card_2026-12.png'));
      expect(capturedArgs?['mimeType'], equals('image/png'));
      expect(capturedArgs?['bytes'], equals(samplePng));
      expect(
        result.savedLocation,
        equals('Downloads/Savoryx/savoryx_health_card_2026-12.png'),
      );
      expect(result.shared, isFalse);
    });

    test('encodes PDF 1.4 payload and invokes shareFile via MethodChannel',
        () async {
      String? invokedMethod;
      Uint8List? sentBytes;
      String? sentMime;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        invokedMethod = call.method;
        final args = call.arguments as Map<Object?, Object?>;
        sentBytes = args['bytes'] as Uint8List?;
        sentMime = args['mimeType'] as String?;
        return '/cache/exports/savoryx_health_card_2026-12.pdf';
      });

      const engine = ReportExportEngine.withChannel(channel);
      const useCase = ExportHealthReportUseCase(engine);

      final result = await useCase(
        ReportExportRequest(
          pngBytes: samplePng,
          rgbaBytes: sampleRgba,
          imageWidth: 2,
          imageHeight: 2,
          periodLabel: '2026-12',
          format: ReportExportFormat.pdf,
          action: ReportExportAction.share,
        ),
      );

      expect(invokedMethod, equals('shareFile'));
      expect(sentMime, equals('application/pdf'));
      expect(sentBytes, isNotNull);
      expect(latin1.decode(sentBytes!).startsWith('%PDF-1.4\n'), isTrue);
      expect(result.shared, isTrue);
      expect(result.fileName, equals('savoryx_health_card_2026-12.pdf'));
    });

    test('wraps MissingPluginException into DatabaseException cleanly',
        () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);

      const engine = ReportExportEngine.withChannel(channel);
      const useCase = ExportHealthReportUseCase(engine);

      await expectLater(
        () => useCase(
          ReportExportRequest(
            pngBytes: samplePng,
            rgbaBytes: sampleRgba,
            imageWidth: 2,
            imageHeight: 2,
            periodLabel: '2026-12',
            format: ReportExportFormat.png,
            action: ReportExportAction.save,
          ),
        ),
        throwsA(isA<DatabaseException>()),
      );
    });
  });

  group('ExportActionSheet Widget Tests (Task #110)', () {
    testWidgets('selects PNG format and triggers save & share callbacks',
        (WidgetTester tester) async {
      ExportSheetSelection? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExportActionSheet(
              periodLabel: '2026-12',
              isPrivacyMasked: true,
              onSelected: (value) => selected = value,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ekspor Executive Health Card'), findsOneWidget);
      expect(find.textContaining('Nominal saldo tersamar'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('export_format_png')),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('export_save_button')),
      );
      await tester.pumpAndSettle();

      expect(selected?.format, equals(ReportExportFormat.png));
      expect(selected?.action, equals(ReportExportAction.save));

      await tester.tap(
        find.byKey(const ValueKey<String>('export_format_pdf')),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('export_share_button')),
      );
      await tester.pumpAndSettle();

      expect(selected?.format, equals(ReportExportFormat.pdf));
      expect(selected?.action, equals(ReportExportAction.share));
    });
  });
}
