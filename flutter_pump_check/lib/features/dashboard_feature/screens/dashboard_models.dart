part of 'dashboard_screen.dart';

class _MetricAggregate {
  final int calories;
  final int minutes;
  final int days;

  const _MetricAggregate({
    required this.calories,
    required this.minutes,
    required this.days,
  });
}

class _StatsShareData {
  final Map<MetricPeriod, _MetricAggregate> periodAggregates;
  final int longestStreak;
  final String bestWeek;
  final String bestMonth;

  const _StatsShareData({
    required this.periodAggregates,
    required this.longestStreak,
    required this.bestWeek,
    required this.bestMonth,
  });

  _MetricAggregate aggregateFor(MetricPeriod period) {
    return periodAggregates[period] ??
        const _MetricAggregate(calories: 0, minutes: 0, days: 0);
  }
}

class _GroupTotals {
  final int calories;
  final int minutes;

  const _GroupTotals({required this.calories, required this.minutes});
}

class _GroupLeaderboardItem {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final String name;
  final int memberCount;
  final _GroupTotals totals;

  const _GroupLeaderboardItem({
    required this.doc,
    required this.name,
    required this.memberCount,
    required this.totals,
  });
}

class _LeaderboardMember {
  final String userId;
  final String name;
  final int calories;
  final int minutes;
  final String photoUrl;
  final bool isCurrentUser;
  final bool isBot;

  const _LeaderboardMember({
    required this.userId,
    required this.name,
    required this.calories,
    required this.minutes,
    this.photoUrl = '',
    this.isCurrentUser = false,
    this.isBot = false,
  });

  bool get canRemove => !isCurrentUser && !isBot;
  bool get canMessage => !isCurrentUser && !isBot;

  IconData get icon {
    if (isCurrentUser) return Icons.person;
    if (isBot) return Icons.smart_toy_outlined;
    return Icons.local_fire_department;
  }
}

class _ConversationThread {
  final String conversationId;
  final String otherUserId;
  final String otherName;
  final String lastText;
  final DateTime lastAt;

  const _ConversationThread({
    required this.conversationId,
    required this.otherUserId,
    required this.otherName,
    required this.lastText,
    required this.lastAt,
  });
}

class _GroupDetailsData {
  final List<_GroupMemberPerformance> members;
  final Set<String> friendIds;

  const _GroupDetailsData({required this.members, required this.friendIds});
}

class _GroupMemberPerformance {
  final String userId;
  final String name;
  final String username;
  final int calories;
  final int minutes;
  final int goalCalories;

  const _GroupMemberPerformance({
    required this.userId,
    required this.name,
    required this.username,
    required this.calories,
    required this.minutes,
    required this.goalCalories,
  });

  bool get goalMet => goalCalories > 0 && calories >= goalCalories;
}

class _GroupInviteOption {
  final String userId;
  final String name;
  final String username;

  const _GroupInviteOption({
    required this.userId,
    required this.name,
    required this.username,
  });
}

class _InviteResolution {
  final Set<String> userIds;
  final Map<String, String> usernamesById;
  final List<String> missingUsernames;

  const _InviteResolution({
    required this.userIds,
    required this.usernamesById,
    required this.missingUsernames,
  });
}
