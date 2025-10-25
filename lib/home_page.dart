import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:seguridad/data_manager.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DataManager _dataManager = DataManager();
  final TextEditingController _controller = TextEditingController();
  String _sensitiveData = "No hay datos";

  @override
  void initState() {
    super.initState();
    // --- ¡CAMBIO IMPORTANTE! ---
    // Llama a la nueva función de inicialización que
    // maneja el orden de borrado y carga.
    _initializeApp();
  }

  // --- ¡NUEVA FUNCIÓN DE INICIO! ---
  // Esta función controla el orden de las operaciones.
  Future<void> _initializeApp() async {
    // 1. Revisa si la app se abrió al tocar una notificación (estando CERRADA)
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null &&
        initialMessage.data['action'] == 'WIPE_DATA') {
      print("--- App abierta desde notificación (estaba CERRADA) ---");
      print("¡ACCIÓN DE BORRADO DETECTADA!");
      // 2. BORRA LOS DATOS ANTES DE CARGAR NADA
      await _dataManager.wipeAllSensitiveData();
    }

    // 3. AHORA SÍ, carga los datos (que estarán vacíos si se borraron)
    await _loadData();

    // 4. Configura los listeners para futuros mensajes (app abierta o en segundo plano)
    _setupFCMListeners();
  }

  // Carga los datos en la UI
  Future<void> _loadData() async {
    final data = await _dataManager.loadSensitiveData();
    if (mounted) {
      setState(() {
        _sensitiveData = data ?? "No hay datos";
      });
    }
  }

  // Guarda los datos del TextField
  void _saveData() async {
    if (_controller.text.isNotEmpty) {
      await _dataManager.saveSensitiveData(_controller.text);
      _controller.clear();
      _loadData(); // Recarga para mostrar
    }
  }

  // --- ¡RENOMBRADA! ---
  // Solo configura los listeners, la comprobación inicial ya se hizo.
  void _setupFCMListeners() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Pide permisos (necesario para iOS)
    await messaging.requestPermission();

    // Obtén el token
    final token = await messaging.getToken();
    print("====================");
    print("FCM Token: $token");
    print("====================");

    // 1. Listener para App ABIERTA (Primer Plano)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("--- Mensaje en Primer Plano Recibido ---");
      if (message.data['action'] == 'WIPE_DATA') {
        print("¡ACCIÓN DE BORRADO DETECTADA (PRIMER PLANO)!");
        // Borra y luego recarga la UI
        _dataManager.wipeAllSensitiveData().then((_) => _loadData());
      }
    });

    // 2. Listener para App EN SEGUNDO PLANO (Minimizada)
    // Se ejecuta cuando el usuario toca la notificación
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("--- App abierta desde notificación (estaba en SEGUNDO PLANO) ---");
      if (message.data['action'] == 'WIPE_DATA') {
        print("¡ACCIÓN DE BORRADO DETECTADA (SEGUNDO PLANO)!");
        // Borra y luego recarga la UI
        _dataManager.wipeAllSensitiveData().then((_) => _loadData());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo de Wipe Remoto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Dato Sensible Actual:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _sensitiveData,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Escribe un nuevo dato secreto',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _saveData,
              child: const Text('Guardar Dato'),
            ),
            const SizedBox(height: 12),
            // Botón para refrescar y ver si los datos se borraron
            OutlinedButton(
              onPressed: _loadData,
              child: const Text('Recargar Dato'),
            ),
          ],
        ),
      ),
    );
  }
}
