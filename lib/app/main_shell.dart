import 'package:flutter/material.dart';

import '../data/repositories/cat_repository.dart';
import '../features/breeds/breeds_controller.dart';
import '../features/breeds/breeds_page.dart';
import '../features/home/home_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({required this.repository, super.key});

  final CatRepository repository;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final BreedsController _breedsController;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _breedsController = BreedsController(widget.repository);
  }

  @override
  void dispose() {
    _breedsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final barColor =
        theme.bottomNavigationBarTheme.backgroundColor ?? theme.colorScheme.surface;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(repository: widget.repository),
          BreedsPage(
            controller: _breedsController,
            isActive: _currentIndex == 1,
          ),
        ],
      ),
      bottomNavigationBar: Material(
        color: barColor,
        elevation: theme.bottomNavigationBarTheme.elevation ?? 8,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Theme(
              data: Theme.of(context).copyWith(
                splashFactory: NoSplash.splashFactory,
                highlightColor: Colors.transparent,
              ),
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                backgroundColor: barColor,
                elevation: 0,
                showSelectedLabels: false,
                showUnselectedLabels: false,
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                items: [
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.home),
                    label: 'Коты',
                  ),
                  BottomNavigationBarItem(
                    icon: Semantics(
                      identifier: 'breeds_tab',
                      child: const Icon(Icons.list),
                    ),
                    label: 'Породы',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
