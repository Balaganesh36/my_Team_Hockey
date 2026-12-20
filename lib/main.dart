import 'package:flutter/material.dart';
import 'core/constants/app_constants.dart';
import 'core/navigation/app_navigation.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HockeyPlatformApp());
}

class HockeyPlatformApp extends StatefulWidget {
  final AppState? initialState;

  const HockeyPlatformApp({super.key, this.initialState});

  @override
  State<HockeyPlatformApp> createState() => _HockeyPlatformAppState();
}

class _HockeyPlatformAppState extends State<HockeyPlatformApp> {
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = widget.initialState ?? AppState();
    _appState.init();
  }

  @override
  void dispose() {
    if (widget.initialState == null) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _appState,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        theme: AppTheme.darkTheme,
        home: const AppNavigationShell(),
      ),
    );
  }
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const HockeyPlatformApp();
  }
}
