import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/homepage.dart';
import 'pages/main_shell.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lbsgryynoeamrvoigugz.supabase.co',
    anonKey: 'sb_publishable_4z6qzyeWqp2lxOBv2xUO-g_t7U5x0SX',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pill Reminder',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: Supabase.instance.client.auth.currentSession == null
    ? const HomePage()
    : const MainShell(),

    );
  }
}
