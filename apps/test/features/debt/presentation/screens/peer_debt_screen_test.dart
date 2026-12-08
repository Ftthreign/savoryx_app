import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';
import 'package:savoryx/features/debt/domain/usecases/watch_active_debts_usecase.dart';
import 'package:savoryx/features/debt/presentation/screens/peer_debt_screen.dart';
import 'package:savoryx/features/debt/presentation/widgets/clay_debt_card.dart';

class _FakeScreenDebtRepository implements DebtRepository {
  _FakeScreenDebtRepository(this.debts);

  final List<DebtEntity> debts;

  @override
  Future<void> createSplitBillTransaction(SplitBillRequest request) async {}

  @override
  Stream<List<DebtEntity>> watchDebts({
    DebtType? type,
    bool includeSettled = false,
  }) {
    final filtered = debts.where((d) {
      if (type != null && d.type != type) return false;
      if (!includeSettled && d.isSettled) return false;
      return true;
    }).toList();
    return Stream<List<DebtEntity>>.value(filtered);
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 8);

  List<DebtEntity> sampleDebts() => [
        DebtEntity(
          id: 'lent-no-due',
          personName: 'Zaki',
          type: DebtType.lent,
          totalAmount: BigInt.from(80000),
          remainingAmount: BigInt.from(80000),
          createdAt: now,
          updatedAt: now,
        ),
        DebtEntity(
          id: 'lent-soon',
          personName: 'Andi Pratama',
          type: DebtType.lent,
          totalAmount: BigInt.from(150000),
          remainingAmount: BigInt.from(150000),
          dueDate: DateTime.utc(2026, 12, 10),
          createdAt: now,
          updatedAt: now,
        ),
        DebtEntity(
          id: 'lent-settled',
          personName: 'Bunga',
          type: DebtType.lent,
          totalAmount: BigInt.from(50000),
          remainingAmount: BigInt.zero,
          isSettled: true,
          dueDate: DateTime.utc(2026, 12, 1),
          createdAt: now,
          updatedAt: now,
        ),
        DebtEntity(
          id: 'borrowed-active',
          personName: 'Candra',
          type: DebtType.borrowed,
          totalAmount: BigInt.from(200000),
          remainingAmount: BigInt.from(200000),
          dueDate: DateTime.utc(2026, 12, 12),
          createdAt: now,
          updatedAt: now,
        ),
      ];

  group('PeerDebtScreen Widget Tests', () {
    testWidgets('displays summary totals, sorts by nearest dueDate, and switches Lent/Borrowed tabs',
        (tester) async {
      final useCase =
          WatchActiveDebtsUseCase(_FakeScreenDebtRepository(sampleDebts()));

      await tester.pumpWidget(
        MaterialApp(
          home: PeerDebtScreen(
            watchActiveDebtsUseCase: useCase,
            referenceDate: now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Active totals: Lent = 80k + 150k = 230k (settled 50k excluded), Borrowed = 200k
      expect(find.text('Rp 230.000'), findsOneWidget);
      expect(find.text('Rp 200.000'), findsOneWidget);

      // Default tab is Lent, settled hidden
      expect(find.text('Andi Pratama'), findsOneWidget);
      expect(find.text('Zaki'), findsOneWidget);
      expect(find.text('Bunga'), findsNothing);
      expect(find.text('Candra'), findsNothing);

      // Nearest due date ('Andi Pratama') appears above null dueDate ('Zaki')
      final andiTop = tester.getTopLeft(find.text('Andi Pratama')).dy;
      final zakiTop = tester.getTopLeft(find.text('Zaki')).dy;
      expect(andiTop, lessThan(zakiTop));

      // Switch to Borrowed tab
      await tester.tap(find.byKey(const Key('debt_tab_borrowed')));
      await tester.pumpAndSettle();

      expect(find.text('Candra'), findsOneWidget);
      expect(find.text('Andi Pratama'), findsNothing);
    });

    testWidgets('Tampilkan Lunas toggle reveals settled debts below active ones',
        (tester) async {
      final useCase =
          WatchActiveDebtsUseCase(_FakeScreenDebtRepository(sampleDebts()));

      await tester.pumpWidget(
        MaterialApp(
          home: PeerDebtScreen(
            watchActiveDebtsUseCase: useCase,
            referenceDate: now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bunga'), findsNothing);

      await tester.tap(find.byKey(const Key('debt_show_settled_toggle')));
      await tester.pumpAndSettle();

      expect(find.text('Bunga'), findsOneWidget);
      expect(find.text('Lunas'), findsOneWidget);

      // Settled ('Bunga') must appear below unsettled ('Zaki')
      final zakiTop = tester.getTopLeft(find.text('Zaki')).dy;
      final bungaTop = tester.getTopLeft(find.text('Bunga')).dy;
      expect(bungaTop, greaterThan(zakiTop));
    });

    testWidgets('renders cleanly at 320px narrow width and Dark Mode without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final useCase =
          WatchActiveDebtsUseCase(_FakeScreenDebtRepository(sampleDebts()));

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: PeerDebtScreen(
            watchActiveDebtsUseCase: useCase,
            referenceDate: now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ClayDebtCard), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });
}
