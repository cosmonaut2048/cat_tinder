import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/breed.dart';
import 'breeds_controller.dart';

class BreedsPage extends StatefulWidget {
  const BreedsPage({
    required this.controller,
    required this.isActive,
    super.key,
  });

  final BreedsController controller;
  final bool isActive;

  @override
  State<BreedsPage> createState() => _BreedsPageState();
}

class _BreedsPageState extends State<BreedsPage> {
  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      _loadBreedsAfterBuild();
    }
  }

  @override
  void didUpdateWidget(covariant BreedsPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.isActive && widget.isActive) {
      _loadBreedsAfterBuild();
    }
  }

  void _loadBreedsAfterBuild() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      widget.controller.loadIfNeeded();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.controller,
      child: const _BreedsView(),
    );
  }
}

class _BreedsView extends StatelessWidget {
  const _BreedsView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BreedsController>();
    final state = controller.state;

    if (state.isLoading && !state.hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!state.hasData && state.errorMessage != null) {
      return _BreedsErrorView(
        message: state.errorMessage!,
        onRetry: controller.retry,
      );
    }

    if (!state.hasData) {
      return _BreedsErrorView(
        message: 'Список пород пуст',
        onRetry: controller.retry,
      );
    }

    return Column(
      children: [
        if (state.isLoading) const LinearProgressIndicator(),

        if (state.errorMessage != null)
          _ErrorBanner(message: state.errorMessage!, onRetry: controller.retry),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  itemCount: state.breeds.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final breed = state.breeds[index];

                    return _BreedListItem(
                      breed: breed,
                      onTap: () => _showBreedDetails(context, breed),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showBreedDetails(BuildContext context, Breed breed) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return _BreedDetailsSheet(breed: breed);
      },
    );
  }
}

class _BreedListItem extends StatelessWidget {
  const _BreedListItem({required this.breed, required this.onTap});

  final Breed breed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(breed.name),
        subtitle: Text(
          breed.origin ?? 'Происхождение не указано',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _BreedDetailsSheet extends StatelessWidget {
  const _BreedDetailsSheet({required this.breed});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(breed.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Text(breed.description ?? 'Описание отсутствует'),
            const SizedBox(height: 24),
            _Characteristic(
              title: 'Происхождение',
              value: breed.origin ?? 'Нет данных',
            ),
            _Characteristic(
              title: 'Темперамент',
              value: breed.temperament ?? 'Нет данных',
            ),
            _Characteristic(
              title: 'Продолжительность жизни',
              value: breed.lifeSpan ?? 'Нет данных',
            ),
            _Characteristic(
              title: 'Вес',
              value: breed.weight?.metric ?? 'Нет данных',
            ),
          ],
        ),
      ),
    );
  }
}

class _Characteristic extends StatelessWidget {
  const _Characteristic({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }
}

class _BreedsErrorView extends StatelessWidget {
  const _BreedsErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Semantics(
              identifier: 'retry_button',
              child: ElevatedButton(
                key: const ValueKey('retry_button'),
                onPressed: onRetry,
                child: const Text('Повторить'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      content: Text(message),
      actions: [TextButton(onPressed: onRetry, child: const Text('Повторить'))],
    );
  }
}
