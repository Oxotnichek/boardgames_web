import 'package:boardgames_web/models/app_user.dart';
import 'package:boardgames_web/models/board_game.dart';
import 'package:boardgames_web/models/genre.dart';
import 'package:boardgames_web/models/role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BoardGame.fromJson', () {
    test('отсутствующие поля не приводят к исключению', () {
      final game = BoardGame.fromJson({'id': 1});
      expect(game.title, '');
      expect(game.genreIds, isEmpty);
      expect(game.designerIds, isEmpty);
      expect(game.minPlayers, 1);
    });

    test('разбирает полную карточку', () {
      final game = BoardGame.fromJson({
        'id': 7,
        'title': 'Катан',
        'sku': 'CATAN',
        'year': 1995,
        'minPlayers': 3,
        'maxPlayers': 4,
        'playTimeMinutes': 90,
        'ageFrom': 10,
        'complexity': 2.3,
        'publisherId': 1,
        'genreIds': [1, 2],
        'designerIds': [3],
        'stockTotal': 5,
        'stockAvailable': 2,
      });
      expect(game.title, 'Катан');
      expect(game.playersLabel, '3–4');
      expect(game.isDeleted, isFalse);
    });
  });

  group('Genre.fromJson', () {
    test('частичный JSON даёт значения по умолчанию', () {
      final genre = Genre.fromJson({'id': 2});
      expect(genre.name, '');
      expect(genre.description, '');
    });
  });

  group('AppUser.fromJson', () {
    test('роль по умолчанию member при отсутствии поля', () {
      final user = AppUser.fromJson({'id': 1, 'username': 'guest'});
      expect(user.role, Role.member);
      expect(user.displayName, 'guest');
    });
  });
}
