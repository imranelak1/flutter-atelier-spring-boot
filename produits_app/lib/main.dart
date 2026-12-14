import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/categorie_provider.dart';
import 'providers/client_provider.dart';
import 'providers/commande_provider.dart';
import 'providers/produit_provider.dart';
import 'screens/home_screen.dart';
import 'services/api.dart';
import 'services/categorie_service.dart';
import 'services/client_service.dart';
import 'services/commande_service.dart';
import 'services/produit_service.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.client});
  final http.Client? client;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xff00564a),
      primary: const Color(0xff00564a),
      surface: const Color(0xfff8f9f7),
    );
    return MultiProvider(
      providers: [
        Provider(
          create: (_) => Api(client ?? http.Client()),
          dispose: (_, api) => api.client.close(),
        ),
        ChangeNotifierProvider(
          create: (ctx) =>
              ProduitProvider(ProduitService(ctx.read<Api>()))..loadProduits(),
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (ctx) =>
              CategorieProvider(CategorieService(ctx.read<Api>()))
                ..loadCategories(),
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (ctx) =>
              ClientProvider(ClientService(ctx.read<Api>()))..loadClients(),
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (ctx) => CommandeProvider(CommandeService(ctx.read<Api>())),
        ),
      ],
      child: MaterialApp(
        title: 'Comptoir',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: scheme,
          textTheme: const TextTheme(
            headlineLarge: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: -1.1,
            ),
            titleMedium: TextStyle(fontWeight: FontWeight.w600),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          navigationBarTheme: NavigationBarThemeData(
            height: 72,
            backgroundColor: Colors.white,
            indicatorColor: scheme.primaryContainer,
          ),
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            elevation: 2,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
