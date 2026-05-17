import 'package:flutter/material.dart';
import 'package:project_practice/routing/app_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://fwmsjgbfgaoygktxgeat.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ3bXNqZ2JmZ2FveWdrdHhnZWF0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc0MzQxOTIsImV4cCI6MjA5MzAxMDE5Mn0.Fgc6OoMwFoxHrjuSE2eiJKJ5AuJFzgSKwqqvHKJutA4',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}
