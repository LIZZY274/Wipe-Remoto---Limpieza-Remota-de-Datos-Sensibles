import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:seguridad/data_manager.dart';
import 'package:seguridad/home_page.dart';

// --- IMPORTANTE ---
// El manejador de mensajes en segundo plano DEBE ser una función
// de nivel superior (fuera de cualquier clase).
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  // Asegúrate de inicializar Firebase aquí también
  await Firebase.initializeApp();
  print("--- Mensaje en Background Recibido ---");
  print("Datos del mensaje: ${message.data}");

  // Comprueba si el mensaje contiene la acción de borrado
  if (message.data['action'] == 'WIPE_DATA') {
    print("¡ACCIÓN DE BORRADO DETECTADA!");
    await DataManager().wipeAllSensitiveData();
  }
}

void main() async {
  // Asegura la inicialización de los widgets
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa Firebase
  await Firebase.initializeApp();

  // Configura el manejador de mensajes en segundo plano
  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wipe App',
      theme: ThemeData(primarySwatch: Colors.red),
      home: const HomePage(),
    );
  }
}