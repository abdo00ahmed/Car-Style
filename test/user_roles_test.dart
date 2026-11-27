import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/core/constant/user_roles.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';

void main() {
  group('UserRoles', () {
    test('normalizes roadside worker role values', () {
      expect(UserRoles.normalize(UserRoles.roadsideWorker), 'roadside_worker');
      expect(UserRoles.normalize('/roadside-worker'), 'roadside_worker');
      expect(UserRoles.normalize('roadside-worker'), 'roadside_worker');
    });

    test('routes roadside workers to the roadside worker screen', () {
      expect(
        UserRoles.homeRouteFor(UserRoles.roadsideWorker),
        '/roadside-worker',
      );
      expect(UserRoles.homeRouteFor('/roadside-worker'), '/roadside-worker');
    });

    test('preserves the roadside worker role in a new user document', () {
      final user = RegisterUserDTO(role: UserRoles.roadsideWorker);

      expect(user.toJson()['role'], UserRoles.roadsideWorker);
    });

    test('keeps unknown roles on the customer route', () {
      expect(UserRoles.homeRouteFor('unknown'), '/customer');
    });
  });
}
