import 'package:flutter/material.dart';

import 'app/app_theme.dart';
import 'app/main_shell.dart';
import 'core/network/api_client.dart';
import 'data/repositories/cat_repository.dart';

void main() {
  final apiClient = ApiClient();
  final repository = CatRepository(apiClient);

  runApp(CatTinderApp(repository: repository));
}

class CatTinderApp extends StatelessWidget {
  const CatTinderApp({required this.repository, super.key});

  final CatRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кототиндер',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: MainShell(repository: repository),
    );
  }
}
