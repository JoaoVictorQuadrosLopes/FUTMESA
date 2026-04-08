import 'package:flutter/material.dart';
import 'routes/app_router.dart';

class FutmesaApp extends StatelessWidget {
  const FutmesaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Futmesa Arena',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      initialRoute: '/',
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
} 