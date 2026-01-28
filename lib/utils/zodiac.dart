// lib/utils/zodiac.dart
String zodiacFromBirthday(DateTime b) {
  final m = b.month;
  final d = b.day;
  if ((m == 1 && d >= 20) || (m == 2 && d <= 18)) return '水瓶座';
  if ((m == 2 && d >= 19) || (m == 3 && d <= 20)) return '双鱼座';
  if ((m == 3 && d >= 21) || (m == 4 && d <= 19)) return '白羊座';
  if ((m == 4 && d >= 20) || (m == 5 && d <= 20)) return '金牛座';
  if ((m == 5 && d >= 21) || (m == 6 && d <= 21)) return '双子座';
  if ((m == 6 && d >= 22) || (m == 7 && d <= 22)) return '巨蟹座';
  if ((m == 7 && d >= 23) || (m == 8 && d <= 22)) return '狮子座';
  if ((m == 8 && d >= 23) || (m == 9 && d <= 22)) return '处女座';
  if ((m == 9 && d >= 23) || (m == 10 && d <= 23)) return '天秤座';
  if ((m == 10 && d >= 24) || (m == 11 && d <= 22)) return '天蝎座';
  if ((m == 11 && d >= 23) || (m == 12 && d <= 21)) return '射手座';
  return '摩羯座';
}
