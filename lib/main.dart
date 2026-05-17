import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // <─── AGREGADO
import 'core/di/injection_container.dart' as di;
import 'features/laboratorios/presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // AGREGADO: Carga el archivo secreto en memoria antes de que inicie la app
  await dotenv.load(fileName: ".env");

  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laboratorios ITSH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A1F2E),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
