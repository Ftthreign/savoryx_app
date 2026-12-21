import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/widgets/clay_bottom_nav_bar.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_bloc.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_event.dart';
import 'package:savoryx/features/navigation/presentation/widgets/health_tab.dart';
import 'package:savoryx/features/navigation/presentation/widgets/overview_tab.dart';
import 'package:savoryx/features/navigation/presentation/widgets/settings_tab.dart';
import 'package:savoryx/features/navigation/presentation/widgets/vaults_tab.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_bloc.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_event.dart';
import 'package:savoryx/features/transaction/presentation/widgets/rapid_input_modal.dart';

/// Main navigation shell housing the four primary tabs within an IndexedStack.
/// Tab state and scroll offsets are completely preserved across tab switches.
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    super.key,
    this.initialIndex = 0,
    this.analyticsBloc,
    this.healthCardBloc,
    this.notificationParserBloc,
  });

  final int initialIndex;
  final AnalyticsBloc? analyticsBloc;
  final HealthCardBloc? healthCardBloc;
  final NotificationParserBloc? notificationParserBloc;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell>
    with WidgetsBindingObserver {
  late int _currentIndex;
  bool _didResolveBlocs = false;
  AnalyticsBloc? _ownedAnalyticsBloc;
  HealthCardBloc? _ownedHealthCardBloc;
  NotificationParserBloc? _ownedParserBloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentIndex = widget.initialIndex;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didResolveBlocs) {
      return;
    }
    _didResolveBlocs = true;

    if (widget.analyticsBloc == null &&
        _tryFindAncestorBloc<AnalyticsBloc>() == null &&
        getIt.isRegistered<AnalyticsBloc>()) {
      _ownedAnalyticsBloc = getIt<AnalyticsBloc>()
        ..add(const AnalyticsEvent.started());
    }

    if (widget.healthCardBloc == null &&
        _tryFindAncestorBloc<HealthCardBloc>() == null &&
        getIt.isRegistered<HealthCardBloc>()) {
      _ownedHealthCardBloc = getIt<HealthCardBloc>()
        ..add(const HealthCardEvent.started());
    }

    if (widget.notificationParserBloc == null &&
        _tryFindAncestorBloc<NotificationParserBloc>() == null &&
        getIt.isRegistered<NotificationParserBloc>()) {
      _ownedParserBloc = getIt<NotificationParserBloc>()
        ..add(const NotificationParserEvent.started(listenNativeStream: true));
    }
  }

  T? _tryFindAncestorBloc<T extends StateStreamableSource<Object?>>() {
    final provider = context.findAncestorWidgetOfExactType<BlocProvider<T>>();
    if (provider != null) {
      return BlocProvider.of<T>(context, listen: false);
    }
    return null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final parserBloc = widget.notificationParserBloc ??
          _ownedParserBloc ??
          _tryFindAncestorBloc<NotificationParserBloc>();
      if (parserBloc != null && !parserBloc.isClosed) {
        parserBloc.add(
          const NotificationParserEvent.refreshPermissionRequested(),
        );
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final ownedAnalytics = _ownedAnalyticsBloc;
    if (ownedAnalytics != null && !ownedAnalytics.isClosed) {
      ownedAnalytics.close();
    }
    final ownedHealthCard = _ownedHealthCardBloc;
    if (ownedHealthCard != null && !ownedHealthCard.isClosed) {
      ownedHealthCard.close();
    }
    final ownedParser = _ownedParserBloc;
    if (ownedParser != null && !ownedParser.isClosed) {
      ownedParser.close();
    }
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
    }
  }

  void _openRapidInput() {
    RapidInputModal.show(context);
  }

  @override
  Widget build(BuildContext context) {
    Widget shell = Scaffold(
      body: Stack(
        children: <Widget>[
          // IndexedStack preserves tab states cleanly without rebuilding
          IndexedStack(
            index: _currentIndex,
            children: const <Widget>[
              OverviewTab(),
              VaultsTab(),
              HealthTab(),
              SettingsTab(),
            ],
          ),

          // Floating Pill Bottom Navigation Bar
          Positioned(
            left: 0.0,
            right: 0.0,
            bottom: 0.0,
            child: ClayBottomNavBar(
              currentIndex: _currentIndex,
              onTap: _onTabSelected,
              onFabTap: _openRapidInput,
            ),
          ),
        ],
      ),
    );

    final activeAnalytics = widget.analyticsBloc ?? _ownedAnalyticsBloc;
    if (activeAnalytics != null) {
      shell = BlocProvider<AnalyticsBloc>.value(
        value: activeAnalytics,
        child: shell,
      );
    }

    final activeHealthCard = widget.healthCardBloc ?? _ownedHealthCardBloc;
    if (activeHealthCard != null) {
      shell = BlocProvider<HealthCardBloc>.value(
        value: activeHealthCard,
        child: shell,
      );
    }

    final activeParser = widget.notificationParserBloc ?? _ownedParserBloc;
    if (activeParser != null) {
      shell = BlocProvider<NotificationParserBloc>.value(
        value: activeParser,
        child: shell,
      );
    }

    return shell;
  }
}
