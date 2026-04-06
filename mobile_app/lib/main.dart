import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'providers/dashboard_provider.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const PoultryGuardApp());
}

class PoultryGuardApp extends StatelessWidget {
  const PoultryGuardApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: MaterialApp(
        title: 'PoultryGuard Pro',
        debugShowCheckedModeBanner: false,
        theme: darkTheme,
        home: const DashboardScreen(),
      ),
    );
  }
}
