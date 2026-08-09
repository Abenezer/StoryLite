import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/database/database.dart';
import '../core/services/session_provider.dart';
import 'router.dart';
import 'theme.dart';

class StoryLiteApp extends StatelessWidget {
  final AppDatabase database;

  const StoryLiteApp({super.key, required this.database});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: database),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp.router(
        title: 'StoryLite',
        theme: StoryLiteTheme.light,
        routerConfig: createRouter(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
