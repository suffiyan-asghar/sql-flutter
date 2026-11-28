import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'api_service.dart';
import 'database_helper.dart';
import 'home_screen.dart';
import 'product_bloc.dart';
import 'settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsService();
  final isDark = await settings.isDarkMode();
  final category = await settings.getLastCategory();
  runApp(
    MyApp(startDark: isDark, initialCategory: category, settings: settings),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.startDark = false,
    this.initialCategory,
    required this.settings,
    this.api,
    this.database,
  });
  final bool startDark;
  final String? initialCategory;
  final SettingsService settings;
  final ApiService? api;
  final DatabaseHelper? database;
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDark = widget.startDark;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProductBloc(
      api: widget.api ?? ApiService(),
      database: widget.database ?? DatabaseHelper(),
      initialCategory: widget.initialCategory,
    )..add(LoadProducts()),
    child: MaterialApp(
      title: 'Product Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(
        settings: widget.settings,
        isDark: _isDark,
        onThemeChanged: (value) async {
          await widget.settings.setDarkMode(value);
          if (mounted) setState(() => _isDark = value);
        },
      ),
    ),
  );
}
