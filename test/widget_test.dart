// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/core/errors/app_exception.dart';
import '../lib/core/network/api_client.dart';
import '../lib/data/models/cat_image.dart';
import '../lib/data/repositories/cat_repository.dart';
import '../lib/main.dart';

class _FailingCatRepository extends CatRepository {
  _FailingCatRepository(ApiClient client) : super(client);

  @override
  Future<CatImage> fetchRandomCat() async {
    throw const AppException(
      AppErrorType.network,
      'Не удалось подключиться к серверу',
    );
  }
}

void main() {
  testWidgets('Ошибка первой загрузки показывает кнопку повтора', (
    tester,
  ) async {
    final client = ApiClient();
    addTearDown(client.dispose);

    await tester.pumpWidget(
      CatTinderApp(repository: _FailingCatRepository(client)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Не удалось подключиться к серверу'), findsOneWidget);
    expect(find.byKey(const ValueKey('retry_button')), findsOneWidget);
  });
}
