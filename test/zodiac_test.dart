// test/zodiac_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mad/utils/zodiac.dart';

void main() {
  test('zodiac boundaries', () {
    expect(zodiacFromBirthday(DateTime(2020, 1, 20)), '水瓶座');
    expect(zodiacFromBirthday(DateTime(2020, 2, 18)), '水瓶座');
    expect(zodiacFromBirthday(DateTime(2020, 2, 19)), '双鱼座');
    expect(zodiacFromBirthday(DateTime(2020, 3, 21)), '白羊座');
    expect(zodiacFromBirthday(DateTime(2020, 12, 25)), '摩羯座');
  });
}
