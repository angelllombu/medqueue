import 'package:flutter_test/flutter_test.dart';
import 'package:medqueue/models/user.dart';

void main() {
  test('role admin dikenali', () {
    final user = User.fromJson(
        {'id': 1, 'name': 'A', 'username': 'a', 'role': 'admin'});
    expect(user.isAdmin, true);
  });
}
