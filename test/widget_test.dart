import 'package:flutter_test/flutter_test.dart';
import 'package:auralyx_music/models/mock_data.dart';

void main() {
  test('formatDuration formata mm:ss', () {
    expect(formatDuration(222), '3:42');
    expect(formatDuration(65), '1:05');
  });
}
