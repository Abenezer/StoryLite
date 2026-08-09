import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/database/database.dart';
import 'router.dart';
import 'theme.dart';

class StoryLiteApp extends StatelessWidget {
  final AppDatabase database;

  const StoryLiteApp({super.key, required this.database});

  @override
  Widget build(BuildContext context) {
    return Provider<AppDatabase>.value(
      value: database,
      child: MaterialApp.router(
        title: 'StoryLite',
        theme: StoryLiteTheme.light,
        routerConfig: createRouter(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
