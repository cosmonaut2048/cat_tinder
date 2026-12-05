import 'package:flutter/material.dart';

import '../../data/models/cat_image.dart';

class CatDetailsPage extends StatelessWidget {
  const CatDetailsPage({required this.cat, super.key});

  final CatImage cat;

  @override
  Widget build(BuildContext context) {
    final breed = cat.primaryBreed;

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const BackButtonIcon(),
          onPressed: () {
            Navigator.of(context).maybePop();
          },
        ),
        title: const Text('Детали кота'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                Image.network(
                  cat.url,
                  height: 320,
                  fit: BoxFit.fitHeight,
                  errorBuilder: (_, _, _) {
                    return const SizedBox(
                      height: 320,
                      child: Center(
                        child: Text('Не удалось загрузить изображение'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  breed?.name ?? 'Порода не указана',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                _InfoRow(
                  title: 'Описание',
                  value: breed?.description ?? 'Нет данных',
                ),
                _InfoRow(
                  title: 'Темперамент',
                  value: breed?.temperament ?? 'Нет данных',
                ),
                _InfoRow(
                  title: 'Происхождение',
                  value: breed?.origin ?? 'Нет данных',
                ),
                _InfoRow(
                  title: 'Продолжительность жизни',
                  value: breed?.lifeSpan ?? 'Нет данных',
                ),
                _InfoRow(
                  title: 'Вес',
                  value: breed?.weight?.metric ?? 'Нет данных',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }
}
