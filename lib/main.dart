import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FutebolApp());
}

class FutebolApp extends StatelessWidget {
  const FutebolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Futebol App',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
