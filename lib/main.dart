import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';
import 'routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/funcionario/providers/funcionario_provider.dart';
import 'features/ponto/providers/ponto_provider.dart';
import 'features/ponto/providers/alerta_provider.dart';
import 'features/perfil/providers/historico_provider.dart';

void main() async {
  // DESATIVAR TODOS OS LOGS EM PRODUÇÃO
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  WidgetsFlutterBinding.ensureInitialized();

  debugPrint("1️⃣ Antes do Firebase");

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint("2️⃣ Firebase inicializado");

    // 🔥 CONFIGURAR FIRESTORE PARA USAR CACHE OFFLINE
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    debugPrint("✅ Firestore configurado com cache offline");

  } catch (e) {
    debugPrint("❌ Firebase erro: $e");
  }

  debugPrint("3️⃣ Antes do runApp");

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FuncionarioProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => PontoProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AlertaProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => HistoricoProvider(),
        ),
      ],
      child: const AppPonto(),
    ),
  );

  debugPrint("4️⃣ Depois do runApp");
}

class AppPonto extends StatelessWidget {
  const AppPonto({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint("5️⃣ AppPonto build");

    // 🔥 MONITORAR CONECTIVIDADE
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      final isConnected = results.any((result) => result != ConnectivityResult.none);
      
      if (isConnected) {
        debugPrint('📡 [APP] Internet reconectada! Sincronizando pendentes...');
        try {
          final pontoProvider = Provider.of<PontoProvider>(context, listen: false);
          pontoProvider.sincronizarPendentes();
          pontoProvider.sincronizarEnderecosPendentes();
        } catch (e) {
          debugPrint('❌ [APP] Erro ao sincronizar: $e');
        }
      }
    });

    return MaterialApp.router(
      title: 'App Ponto',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: appRouter,
    );
  }
}