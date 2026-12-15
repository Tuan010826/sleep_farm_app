typedef DataMap = Map<String, dynamic>;

class SleepLog {
  final int? id;
  final String dateLabel;
  final String bedtime;
  final String wakeupTime;
  final int cycles;
  final int pointsEarned;

  const SleepLog({
    this.id,
    required this.dateLabel,
    required this.bedtime,
    required this.wakeupTime,
    required this.cycles,
    required this.pointsEarned,
  });

  DataMap toMap() {
    return {
      'date_label': dateLabel,
      'bedtime': bedtime,
      'wakeup_time': wakeupTime,
      'cycles': cycles,
      'points_earned': pointsEarned,
    };
  }

  factory SleepLog.fromMap(DataMap map) {
    return SleepLog(
      id: map['id'] as int?,
      dateLabel: map['date_label'] as String,
      bedtime: map['bedtime'] as String,
      wakeupTime: map['wakeup_time'] as String,
      cycles: map['cycles'] as int,
      pointsEarned: map['points_earned'] as int,
    );
  }
}