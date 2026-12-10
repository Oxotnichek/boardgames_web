import 'package:boardgames_web/core/api_exceptions.dart';
import 'package:boardgames_web/models/board_game.dart';
import 'package:boardgames_web/models/board_game_query.dart';
import 'package:boardgames_web/repositories/api_board_game_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late ApiBoardGameRepository repository;

  const sampleGame = BoardGame(
    id: 7,
    title: 'Test',
    sku: 'dup',
    year: 2020,
    minPlayers: 2,
    maxPlayers: 4,
    playTimeMinutes: 60,
    ageFrom: 10,
    complexity: 2.0,
    publisherId: 1,
    genreIds: [1],
    designerIds: [1],
    stockTotal: 5,
    stockAvailable: 5,
  );

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
    adapter = DioAdapter(
      dio: dio,
      matcher: const UrlRequestMatcher(matchMethod: true),
    );
    repository = ApiBoardGameRepository(dio);
  });

  test('find parses paginated games response', () async {
    adapter.onRoute(
      '/games',
      (server) => server.reply(
        200,
        {
          'items': [
            {
              'id': 1,
              'title': 'Каркассон',
              'sku': 'BG-CARC-001',
              'year': 2000,
              'minPlayers': 2,
              'maxPlayers': 5,
              'playTimeMinutes': 45,
              'ageFrom': 7,
              'complexity': 1.9,
              'publisherId': 1,
              'genreIds': [1],
              'designerIds': [1],
              'stockTotal': 10,
              'stockAvailable': 8,
            },
          ],
          'page': 1,
          'size': 10,
          'total': 1,
        },
      ),
      request: Request(method: RequestMethods.get),
    );

    final page = await repository.find(const BoardGameQuery());

    expect(page.items, hasLength(1));
    expect(page.items.first.title, 'Каркассон');
    expect(page.total, 1);
  });

  test('create maps 422 response to ValidationException', () async {
    adapter.onRoute(
      '/games',
      (server) => server.reply(
        422,
        {
          'message': 'Ошибка валидации',
          'errors': {'sku': 'SKU уже занят'},
        },
      ),
      request: Request(method: RequestMethods.post),
    );

    await expectLater(
      repository.create(
        const BoardGame(
          id: 0,
          title: 'Test',
          sku: 'dup',
          year: 2020,
          minPlayers: 2,
          maxPlayers: 4,
          playTimeMinutes: 60,
          ageFrom: 10,
          complexity: 2.0,
          publisherId: 1,
          genreIds: [1],
          designerIds: [1],
          stockTotal: 5,
          stockAvailable: 5,
        ),
      ),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.errors['sku'],
          'sku error',
          'SKU уже занят',
        ),
      ),
    );
  });

  test('find maps connection error to NetworkException', () async {
    adapter.onRoute(
      '/games',
      (server) => server.throws(
        0,
        DioException(
          requestOptions: RequestOptions(path: '/games'),
          type: DioExceptionType.connectionError,
        ),
      ),
      request: Request(method: RequestMethods.get),
    );

    await expectLater(
      repository.find(const BoardGameQuery()),
      throwsA(isA<NetworkException>()),
    );
  });

  test('update maps 409 response to ConflictException', () async {
    adapter.onRoute(
      '/games/7',
      (server) => server.reply(
        409,
        {'message': 'Игра с таким SKU уже существует'},
      ),
      request: Request(method: RequestMethods.put),
    );

    await expectLater(
      repository.update(sampleGame),
      throwsA(
        isA<ConflictException>().having(
          (e) => e.message,
          'message',
          contains('SKU'),
        ),
      ),
    );
  });

  test('softDelete issues DELETE /games/:id', () async {
    var deleteCalled = false;
    adapter.onRoute(
      '/games/3',
      (server) {
        deleteCalled = true;
        return server.reply(204, null);
      },
      request: Request(method: RequestMethods.delete),
    );

    await repository.softDelete(3);
    expect(deleteCalled, isTrue);
  });
}
