import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/features/meeting/presentation/widgets/add_meeting_schedule_dialog.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:halaqa/router/app_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Professional frosted-glass Home screen featuring Instant Create/Join
/// Meeting with short links and a History / Schedule switcher.
class HomeMeetingView extends StatefulWidget {
  const HomeMeetingView({super.key});

  @override
  State<HomeMeetingView> createState() => _HomeMeetingViewState();
}

class _HomeMeetingViewState extends State<HomeMeetingView> {
  final TextEditingController _createTitleController = TextEditingController();
  final TextEditingController _joinInputController = TextEditingController();
  int _selectedTab = 0; // 0 = History, 1 = Schedule

  @override
  void dispose() {
    _createTitleController.dispose();
    _joinInputController.dispose();
    super.dispose();
  }

  Future<void> _launchMeeting(MeetingSessionInfo session) async {
    await HiveHelper.addMeetingHistory(
      MeetingHistoryModel(
        id: session.id,
        title: session.title,
        password: session.password,
        isHost: session.isHost,
        joinedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    context.push(AppRouter.kMeetingRoute, extra: session);
  }

  Future<void> _createAndStartMeeting() async {
    final l10n = S.of(context);
    final rawTitle = _createTitleController.text.trim();
    final session = MeetingSessionInfo.createNew(
      title: rawTitle.isEmpty ? l10n.meetingNameHint : rawTitle,
    );
    await Clipboard.setData(ClipboardData(text: session.shortLink));
    ShowMessage.success(l10n.shortLinkCopied);
    _createTitleController.clear();
    await _launchMeeting(session);
  }

  Future<void> _joinByLinkOrCode() async {
    final l10n = S.of(context);
    final parsed = MeetingSessionInfo.tryParseInput(
      _joinInputController.text,
      fallbackTitle: l10n.meetingHubTitle,
    );
    if (parsed == null) {
      ShowMessage.error(l10n.invalidMeetingLink);
      return;
    }
    _joinInputController.clear();
    await _launchMeeting(parsed);
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) {
      _joinInputController.text = text;
    }
  }

  Future<void> _copyLink(String link) async {
    final l10n = S.of(context);
    await Clipboard.setData(ClipboardData(text: link));
    ShowMessage.success(l10n.shortLinkCopied);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomPad = bottomInset > 0 ? bottomInset + 16 : 24.0;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Clean Header
                    Row(
                      children: [
                        GlassSurface(
                          radius: 16,
                          blurSigma: 8,
                          withShadow: false,
                          padding: const EdgeInsets.all(10),
                          child: Icon(
                            Icons.video_call_rounded,
                            color: scheme.primary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.meetingHubTitle,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                l10n.meetingHubSubtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Create / Join Frosted-Glass Cards
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 680;
                        final createCard = _buildCreateCard(context);
                        final joinCard = _buildJoinCard(context);
                        if (isWide) {
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: createCard),
                                const SizedBox(width: 14),
                                Expanded(child: joinCard),
                              ],
                            ),
                          );
                        }
                        return Column(
                          children: [
                            createCard,
                            const SizedBox(height: 12),
                            joinCard,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Glass Tab Switcher + Add Schedule Button
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: AppGlassStyle.decoration(
                              context,
                              radius: 20,
                              withShadow: false,
                              useGradient: false,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _GlassSegmentTab(
                                    icon: Icons.history_rounded,
                                    label: l10n.meetingHistoryTab,
                                    selected: _selectedTab == 0,
                                    onTap: () =>
                                        setState(() => _selectedTab = 0),
                                  ),
                                ),
                                Expanded(
                                  child: _GlassSegmentTab(
                                    icon: Icons.calendar_month_rounded,
                                    label: l10n.meetingScheduleTab,
                                    selected: _selectedTab == 1,
                                    onTap: () =>
                                        setState(() => _selectedTab = 1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_selectedTab == 1)
                          FilledButton.tonalIcon(
                            onPressed: () =>
                                AddMeetingScheduleDialog.show(context),
                            icon: const Icon(Icons.add_rounded, size: 19),
                            label: Text(l10n.addScheduleAction),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            if (_selectedTab == 0)
              _buildHistorySliver(bottomPad)
            else
              _buildScheduleSliver(bottomPad),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateCard(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return GlassSurface(
      radius: 24,
      blurSigma: 10,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: AppGlassStyle.pillDecoration(
                  context,
                  active: true,
                  radius: 12,
                ),
                child: Icon(
                  Icons.add_circle_outline_rounded,
                  color: scheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.createMeetingAction,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _createTitleController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _createAndStartMeeting(),
            decoration: InputDecoration(
              hintText: l10n.meetingNameHint,
              prefixIcon: const Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _createAndStartMeeting,
            icon: const Icon(Icons.video_call_rounded),
            label: Text(l10n.createMeetingAction),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinCard(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return GlassSurface(
      radius: 24,
      blurSigma: 10,
      useGradient: false,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: AppGlassStyle.pillDecoration(
                  context,
                  active: true,
                  radius: 12,
                ),
                child: Icon(
                  Icons.link_rounded,
                  color: scheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.joinMeetingAction,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _joinInputController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _joinByLinkOrCode(),
            decoration: InputDecoration(
              hintText: l10n.meetingLinkOrCodeHint,
              prefixIcon: const Icon(Icons.qr_code_2_rounded),
              suffixIcon: IconButton(
                onPressed: _pasteFromClipboard,
                icon: const Icon(Icons.content_paste_rounded, size: 19),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: _joinByLinkOrCode,
            icon: const Icon(Icons.login_rounded),
            label: Text(l10n.joinMeetingAction),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySliver(double bottomPad) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ValueListenableBuilder<Box<MeetingHistoryModel>>(
      valueListenable: HiveHelper.meetingHistoryBox.listenable(),
      builder: (context, box, _) {
        final items = box.values.toList()
          ..sort((a, b) => b.joinedAt.compareTo(a.joinedAt));
        if (items.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyStateBox(
              icon: Icons.history_rounded,
              title: l10n.noMeetingHistory,
              subtitle: l10n.noMeetingHistorySubtitle,
            ),
          );
        }

        return SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final session = item.toSessionInfo();
              final dateStr =
                  '${item.joinedAt.year}-${item.joinedAt.month.toString().padLeft(2, '0')}-${item.joinedAt.day.toString().padLeft(2, '0')} '
                  '${item.joinedAt.hour.toString().padLeft(2, '0')}:${item.joinedAt.minute.toString().padLeft(2, '0')}';

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: AppGlassStyle.cardDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: AppGlassStyle.pillDecoration(
                            context,
                            active: true,
                            radius: 12,
                          ),
                          child: Icon(
                            Icons.videocam_rounded,
                            color: scheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: AppGlassStyle.pillDecoration(
                                      context,
                                      active: item.isHost,
                                      radius: 10,
                                    ),
                                    child: Text(
                                      item.isHost
                                          ? l10n.hostBadge
                                          : l10n.guestBadge,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: item.isHost
                                            ? scheme.primary
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                dateStr,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.deleteAction,
                          onPressed: () =>
                              HiveHelper.deleteMeetingHistory(item.id),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: scheme.error,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _copyLink(session.shortLink),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: AppGlassStyle.pillDecoration(
                              context,
                              radius: 14,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.copy_rounded,
                                  size: 14,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  session.shortCode,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () => _launchMeeting(session),
                          icon: const Icon(Icons.login_rounded, size: 17),
                          label: Text(l10n.rejoinAction),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildScheduleSliver(double bottomPad) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return ValueListenableBuilder<Box<MeetingScheduleModel>>(
      valueListenable: HiveHelper.meetingScheduleBox.listenable(),
      builder: (context, box, _) {
        final items = box.values.toList();
        if (items.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyStateBox(
              icon: Icons.calendar_month_rounded,
              title: l10n.noScheduledMeetings,
              subtitle: l10n.noScheduledMeetingsSubtitle,
            ),
          );
        }

        return SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final session = item.toSessionInfo();
              final timeText = TimeOfDay(
                hour: item.hour,
                minute: item.minute,
              ).format(context);
              final summary = _formatScheduleSummary(item, l10n, isArabic);

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: AppGlassStyle.cardDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: AppGlassStyle.pillDecoration(
                            context,
                            active: true,
                            radius: 12,
                          ),
                          child: Icon(
                            Icons.event_available_rounded,
                            color: scheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                summary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.deleteAction,
                          onPressed: () =>
                              HiveHelper.deleteMeetingSchedule(item.id),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: scheme.error,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: AppGlassStyle.pillDecoration(
                                context,
                                active: true,
                                radius: 14,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 14,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    timeText,
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              tooltip: l10n.copyLinkAction,
                              onPressed: () => _copyLink(session.shortLink),
                              icon: const Icon(Icons.copy_rounded, size: 18),
                            ),
                          ],
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () => _launchMeeting(session),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: Text(l10n.startNowAction),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _formatScheduleSummary(
    MeetingScheduleModel item,
    S l10n,
    bool isArabic,
  ) {
    switch (item.recurrenceType) {
      case MeetingRecurrenceType.weekly:
        final names = isArabic
            ? const {
                DateTime.saturday: 'السبت',
                DateTime.sunday: 'الأحد',
                DateTime.monday: 'الإثنين',
                DateTime.tuesday: 'الثلاثاء',
                DateTime.wednesday: 'الأربعاء',
                DateTime.thursday: 'الخميس',
                DateTime.friday: 'الجمعة',
              }
            : const {
                DateTime.saturday: 'Sat',
                DateTime.sunday: 'Sun',
                DateTime.monday: 'Mon',
                DateTime.tuesday: 'Tue',
                DateTime.wednesday: 'Wed',
                DateTime.thursday: 'Thu',
                DateTime.friday: 'Fri',
              };
        final days = item.weekdays.map((d) => names[d] ?? '$d').join('، ');
        return '${l10n.recurrenceWeekly}: $days';
      case MeetingRecurrenceType.monthly:
        return '${l10n.recurrenceMonthly}: ${item.monthDays.join('، ')}';
      case MeetingRecurrenceType.yearlyDates:
        return '${l10n.recurrenceYearlyDates}: ${item.yearlyDates.join('، ')}';
    }
  }
}

class _GlassSegmentTab extends StatelessWidget {
  const _GlassSegmentTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: selected
            ? AppGlassStyle.pillDecoration(context, active: true, radius: 16)
            : BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateBox extends StatelessWidget {
  const _EmptyStateBox({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassSurface(
          radius: 24,
          blurSigma: 8,
          withShadow: false,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 42, color: scheme.primary.withValues(alpha: 0.8)),
              const SizedBox(height: 10),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
