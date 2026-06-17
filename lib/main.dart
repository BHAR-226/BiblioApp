import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/livre_bloc.dart';

import 'repositories/livre_repository.dart';
import 'services/api_service.dart';

import 'screens/liste_livres_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BiblioApp',
      home: BlocProvider(
        create: (context) {
          final api = ApiService();
          final repo = LivreRepository(api);

          return LivreBloc(repo);
        },
        child: const ListeLivresScreen(),
      ),
    );
  }
}