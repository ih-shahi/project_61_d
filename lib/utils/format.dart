import 'package:intl/intl.dart';

class FormatHelper {
  static final DateFormat _dateFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('MMM dd, yyyy HH:mm');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  static String formatDateTime(DateTime date) {
    return _dateTimeFormat.format(date);
  }

  static String formatTime(DateTime date) {
    return _timeFormat.format(date);
  }

  static String formatPercentage(double percentage) {
    return '${percentage.toStringAsFixed(1)}%';
  }

  static String formatScore(double score) {
    return score % 1 == 0 ? score.toInt().toString() : score.toStringAsFixed(1);
  }

  static String formatStars(int? stars) {
    if (stars == null) return '';
    return '⭐' * stars;
  }

  static String formatAttendanceStatus(String? status) {
    switch (status) {
      case 'P':
        return 'Present';
      case 'A':
        return 'Absent';
      default:
        return 'Pass';
    }
  }

  static String getAttendanceStatusEmoji(String? status) {
    switch (status) {
      case 'P':
        return '✅';
      case 'A':
        return '❌';
      default:
        return '➖';
    }
  }
}

