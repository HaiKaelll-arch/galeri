import 'package:intl/intl.dart';

class DateFormatter {
  static final _dayFormat = DateFormat('EEEE', 'id_ID');
  static final _dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');
  static final _timeFormat = DateFormat('HH:mm:ss');

  static String getDayName(DateTime dt) {
    try {
      return _dayFormat.format(dt);
    } catch (_) {
      // Fallback if locale data is not loaded
      const days = [
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Minggu'
      ];
      return days[dt.weekday - 1];
    }
  }

  static String getDateFormatted(DateTime dt) {
    try {
      return _dateFormat.format(dt);
    } catch (_) {
      const months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember'
      ];
      return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
    }
  }

  static String getTimeFormatted(DateTime dt) {
    return _timeFormat.format(dt);
  }

  static String formatHeaderDate(DateTime dt) {
    return '${getDayName(dt)}, ${getDateFormatted(dt)}';
  }
}
