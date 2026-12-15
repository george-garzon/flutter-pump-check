part of 'dashboard_screen.dart';

extension _DashboardSettingsTab on _DashboardScreenState {
  Widget _buildSettingsTab() {
    final user = _user;
    if (user == null) {
      return FutureBuilder<Map<String, dynamic>>(
        key: ValueKey(_settingsRefresh),
        future: _localSettingsData(),
        builder: (context, snapshot) {
          final data = snapshot.data ?? {};
          final goal = _goalCalories(data);
          final defaultMinutes =
              (data['defaultWorkoutMinutes'] as num?)?.toInt() ?? 30;
          final workoutTrackingMode =
              (data['workoutTrackingMode'] as String?) ?? 'appleHealth';
          final streakMode = (data['streakMode'] as String?) ?? 'strict';
          final themeMode = (data['themeMode'] as String?) ?? 'dark';
          final hiddenFriends =
              (data['hiddenFriends'] as List<dynamic>? ?? const []).length;

          return Column(
            children: [
              _topHeader(
                title: 'Settings',
                leading: SizedBox(width: context.dimensions.values.s48),
                trailing: SizedBox(width: context.dimensions.values.s48),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    SizedBox(height: context.dimensions.values.s32),
                    _settingsRow(
                      'Workout tracking',
                      _workoutTrackingModeLabel(workoutTrackingMode),
                      onTap: () =>
                          _showWorkoutTrackingSheet(workoutTrackingMode),
                    ),
                    _settingsRow(
                      'Daily calorie goal',
                      '$goal',
                      onTap: _showGoalSheet,
                    ),
                    if (kDebugMode)
                      _settingsRow(
                        'Default workout duration',
                        '$defaultMinutes min',
                        onTap: () => _showDefaultDurationSheet(defaultMinutes),
                      ),
                    _settingsRow(
                      'Streak mode',
                      _streakModeLabel(streakMode),
                      onTap: () => _showStreakModeSheet(streakMode),
                    ),
                    _settingsRow(
                      'Theme',
                      themeModeLabel(themeMode),
                      onTap: () => _showThemeModeSheet(themeMode),
                    ),
                    SizedBox(
                      height: context.dimensions.values.s28,
                      child: ColoredBox(color: _surface),
                    ),
                    _settingsRow(
                      'Account',
                      'Save to email',
                      onTap: _signInFromSettings,
                    ),
                    _settingsRow(
                      'Reset personalization',
                      'Restart',
                      onTap: _resetPersonalization,
                    ),
                    _settingsRow('Recaps', 'View', onTap: _showRecapsSheet),
                    _settingsRow(
                      'Invite friends',
                      'Share',
                      onTap: _inviteFriends,
                    ),
                    _settingsRow(
                      'Hidden friends',
                      '$hiddenFriends',
                      onTap: () => _showHiddenFriendsSheet(data),
                    ),
                    _settingsRow(
                      'Manage groups',
                      '',
                      onTap: _showManageGroupsPage,
                    ),
                    SizedBox(
                      height: context.dimensions.values.s28,
                      child: ColoredBox(color: _surface),
                    ),
                    _settingsRow('Help and feedback', '', onTap: _showHelpPage),
                    SizedBox(
                      height: context.dimensions.values.s28,
                      child: ColoredBox(color: _surface),
                    ),
                    _settingsRow(
                      'Privacy',
                      '',
                      onTap: () => _showWebDrawer(
                        title: 'Privacy',
                        url: 'https://garzn.com/apps/burncamp/privacy',
                      ),
                    ),
                    _settingsRow(
                      'Terms',
                      '',
                      onTap: () => _showWebDrawer(
                        title: 'Terms',
                        url: 'https://garzn.com/apps/burncamp/terms',
                      ),
                    ),
                    SizedBox(height: _contentBottomPadding(context, 22)),
                  ],
                ),
              ),
            ],
          );
        },
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? {};
        final name = (data['name'] as String?)?.trim();
        final goal = _goalCalories(data);
        final defaultMinutes =
            (data['defaultWorkoutMinutes'] as num?)?.toInt() ?? 30;
        final workoutTrackingMode =
            (data['workoutTrackingMode'] as String?) ?? 'appleHealth';
        final streakMode = (data['streakMode'] as String?) ?? 'strict';
        final themeMode = (data['themeMode'] as String?) ?? 'dark';
        final hiddenFriends =
            (data['hiddenFriends'] as List<dynamic>? ?? const []).length;

        return Column(
          children: [
            _topHeader(
              title: 'Settings',
              leading: SizedBox(width: context.dimensions.values.s48),
              trailing: SizedBox(width: context.dimensions.values.s48),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(height: context.dimensions.values.s32),
                  _settingsRow(
                    'Workout tracking',
                    _workoutTrackingModeLabel(workoutTrackingMode),
                    onTap: () => _showWorkoutTrackingSheet(workoutTrackingMode),
                  ),
                  _settingsRow(
                    'Daily calorie goal',
                    '$goal',
                    onTap: _showGoalSheet,
                  ),
                  if (kDebugMode)
                    _settingsRow(
                      'Default workout duration',
                      '$defaultMinutes min',
                      onTap: () => _showDefaultDurationSheet(defaultMinutes),
                    ),
                  _settingsRow(
                    'Streak mode',
                    _streakModeLabel(streakMode),
                    onTap: () => _showStreakModeSheet(streakMode),
                  ),
                  _settingsRow(
                    'Theme',
                    themeModeLabel(themeMode),
                    onTap: () => _showThemeModeSheet(themeMode),
                  ),
                  SizedBox(
                    height: context.dimensions.values.s28,
                    child: ColoredBox(color: _surface),
                  ),
                  _settingsRow(
                    'Update profile',
                    name?.isNotEmpty == true ? name! : 'Profile',
                    onTap: () => _showProfileSheet(data),
                  ),
                  _settingsRow(
                    'Account',
                    user.email ?? 'Signed in',
                    onTap: _showAccountPage,
                  ),
                  _settingsRow(
                    'Reset personalization',
                    'Restart',
                    onTap: _resetPersonalization,
                  ),
                  _settingsRow('Recaps', 'View', onTap: _showRecapsSheet),
                  _settingsRow(
                    'Invite friends',
                    'Share',
                    onTap: _inviteFriends,
                  ),
                  _settingsRow(
                    'Hidden friends',
                    '$hiddenFriends',
                    onTap: () => _showHiddenFriendsSheet(data),
                  ),
                  _settingsRow(
                    'Manage groups',
                    '',
                    onTap: _showManageGroupsPage,
                  ),
                  SizedBox(
                    height: context.dimensions.values.s28,
                    child: ColoredBox(color: _surface),
                  ),
                  _settingsRow('Help and feedback', '', onTap: _showHelpPage),
                  SizedBox(
                    height: context.dimensions.values.s28,
                    child: ColoredBox(color: _surface),
                  ),
                  _settingsRow(
                    'Privacy',
                    '',
                    onTap: () => _showWebDrawer(
                      title: 'Privacy',
                      url: 'https://garzn.com/apps/burncamp/privacy',
                    ),
                  ),
                  _settingsRow(
                    'Terms',
                    '',
                    onTap: () => _showWebDrawer(
                      title: 'Terms',
                      url: 'https://garzn.com/apps/burncamp/terms',
                    ),
                  ),
                  SizedBox(height: context.dimensions.values.s22),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.dimensions.values.s22,
                    ),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _cream,
                        side: BorderSide(color: _divider),
                        padding: EdgeInsets.symmetric(
                          vertical: context.dimensions.values.s13,
                        ),
                      ),
                      onPressed: _logout,
                      child: Text(
                        'Sign out',
                        style: TextStyle(fontSize: context.textSizes.s16),
                      ),
                    ),
                  ),
                  SizedBox(height: _contentBottomPadding(context, 22)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
