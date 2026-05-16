import 'package:hijri/hijri_calendar.dart';

void main() {
  HijriCalendar.setLocal('ar');
  var today = HijriCalendar.now();
  print('AR Locale: ${today.dayWeName}، ${today.toFormat("dd MMMM yyyy")}');

  HijriCalendar.setLocal('en');
  var todayEn = HijriCalendar.now();
  print('EN Locale: ${todayEn.dayWeName}، ${todayEn.toFormat("dd MMMM yyyy")}');
}
