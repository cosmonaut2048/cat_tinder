import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/cat_image_view.dart';
import '../../data/models/cat_image.dart';
import '../../data/repositories/cat_repository.dart';
import '../cat_details/cat_details_page.dart';
import 'home_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({required this.repository, super.key});

  final CatRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeController(repository)..loadInitialCat(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HomeController>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('Кототиндер')),
      body: SafeArea(child: _HomeBody(state: state)),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<HomeController>();
    final cat = state.currentCat;
    final errorMessage = state.errorMessage;

    void retry() {
      final currentState = controller.state;
      if (currentState.isLoading || currentState.isActionInProgress) {
        return;
      }

      controller.retry();
    }

    if (cat == null) {
      if (state.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                errorMessage ?? 'Кот не найден',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              _RetryButton(onPressed: retry),
            ],
          ),
        ),
      );
    }

    void openDetails() {
      final currentState = controller.state;
      if (currentState.isActionInProgress || currentState.currentCat != cat) {
        return;
      }

      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => CatDetailsPage(cat: cat)),
      );
    }

    void like() {
      controller.handleDecision(liked: true);
    }

    void dislike() {
      controller.handleDecision(liked: false);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final imageHeight = constraints.maxHeight < 600 ? 230.0 : 360.0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  _CatCard(
                    key: ValueKey(cat.id),
                    cat: cat,
                    imageHeight: imageHeight,
                    isBusy: state.isActionInProgress,
                    onLike: like,
                    onDislike: dislike,
                    onOpenDetails: openDetails,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 4,
                      child: state.isActionInProgress
                          ? const LinearProgressIndicator(minHeight: 4)
                          : null,
                    ),
                  ),
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        children: [
                          Text(errorMessage, textAlign: TextAlign.center),
                          const SizedBox(height: 8),
                          _RetryButton(onPressed: retry),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  _ActionPanel(
                    likesCount: state.likesCount,
                    onLike: state.isActionInProgress ? null : like,
                    onDislike: state.isActionInProgress ? null : dislike,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CatCard extends StatefulWidget {
  const _CatCard({
    required this.cat,
    required this.imageHeight,
    required this.isBusy,
    required this.onLike,
    required this.onDislike,
    required this.onOpenDetails,
    super.key,
  });

  final CatImage cat;
  final double imageHeight;
  final bool isBusy;
  final VoidCallback onLike;
  final VoidCallback onDislike;
  final VoidCallback onOpenDetails;

  @override
  State<_CatCard> createState() => _CatCardState();
}

class _CatCardState extends State<_CatCard> {
  static const _swipeThreshold = 48.0;

  double _dragDistance = 0;

  @override
  Widget build(BuildContext context) {
    final breedName = widget.cat.primaryBreed?.name ?? 'Порода не указана';

    return Semantics(
      key: const ValueKey('cat_card'),
      identifier: 'cat_card',
      child: GestureDetector(
        onHorizontalDragStart: widget.isBusy
            ? null
            : (_) {
                _dragDistance = 0;
              },
        onHorizontalDragUpdate: widget.isBusy
            ? null
            : (details) {
                _dragDistance += details.delta.dx;
              },
        onHorizontalDragEnd: widget.isBusy
            ? null
            : (_) {
                if (_dragDistance >= _swipeThreshold) {
                  widget.onLike();
                } else if (_dragDistance <= -_swipeThreshold) {
                  widget.onDislike();
                }
              },
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              GestureDetector(
                onTap: widget.isBusy ? null : widget.onOpenDetails,
                child: CatImageView(
                  url: widget.cat.url,
                  height: widget.imageHeight,
                  width: double.infinity,
                  borderRadius: 0,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Semantics(
                  identifier: 'cat_breed_name',
                  child: Text(
                    breedName,
                    key: const ValueKey('cat_breed_name'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.likesCount,
    required this.onLike,
    required this.onDislike,
  });

  final int likesCount;
  final VoidCallback? onLike;
  final VoidCallback? onDislike;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Semantics(
          identifier: 'dislike_button',
          child: IconButton(
            key: const ValueKey('dislike_button'),
            onPressed: onDislike,
            icon: const Icon(Icons.close),
          ),
        ),
        Semantics(
          identifier: 'like_counter',
          child: Text('$likesCount', key: const ValueKey('like_counter')),
        ),
        Semantics(
          identifier: 'like_button',
          child: IconButton(
            key: const ValueKey('like_button'),
            onPressed: onLike,
            icon: const Icon(Icons.favorite),
          ),
        ),
      ],
    );
  }
}

class _RetryButton extends StatelessWidget {
  const _RetryButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'retry_button',
      child: ElevatedButton(
        key: const ValueKey('retry_button'),
        onPressed: onPressed,
        child: const Text('Повторить'),
      ),
    );
  }
}
