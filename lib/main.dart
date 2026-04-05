import 'dart:io';

import 'package:flutter/material.dart';
import 'package:phonestore_manager/core/router/app_router.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  await configureDependencies();
  runApp(const KCStoreApp());
}

class KCStoreApp extends StatefulWidget {
  const KCStoreApp({super.key});

  @override
  State<KCStoreApp> createState() => _KCStoreAppState();
}

class _KCStoreAppState extends State<KCStoreApp> {
  final _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Kc_store Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _appRouter.config(),
    );
  }
}
