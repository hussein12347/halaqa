import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/core/utils/assets.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/features/meeting/presentation/widgets/add_meeting_schedule_dialog.dart';
import 'package:halaqa/features/meeting/presentation/widgets/saved_pdfs_sheet.dart';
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
  int _mobileActionTab = 0; // 0 = Create, 1 = Join

  @override
  void dispose() {
    _createTitleController.dispose();
    _joinInputController.dispose();
    super.dispose();
  }

  Future<void> _launchMeeting(MeetingSessionInfo session) async {
    final existing = HiveHelper.meetingHistoryBox.get(session.id);
    final resolved = session.withExistingHistory(existing);
    await HiveHelper.addMeetingHistory(
      MeetingHistoryModel(
        id: resolved.id,
        title: resolved.title,
        password: resolved.password,
        isHost: resolved.isHost,
        joinedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    context.push(AppRouter.kMeetingRoute, extra: resolved);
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
    final bottomPad = bottomInset > 0 ? bottomInset + 12 : 16.0;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Clean compact Header
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final showSavedLabel = constraints.maxWidth >= 356;
                        return Row(
                          children: [
                            GlassSurface(
                              radius: 14,
                              blurSigma: 8,
                              withShadow: false,
                              padding: const EdgeInsets.all(7),
                              child: SvgPicture.asset(
                                AppAssets.appIcon,
                                width: 26,
                                height: 26,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.appName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Tooltip(
                              message: l10n.savedLibraryTitle,
                              child: InkWell(
                                onTap: () => showSavedPdfsSheet(context),
                                borderRadius: BorderRadius.circular(13),
                                child: GlassSurface(
                                  radius: 13,
                                  blurSigma: 8,
                                  withShadow: false,
                                  padding: showSavedLabel
                                      ? const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        )
                                      : const EdgeInsets.all(9),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.folder_copy_rounded,
                                        color: scheme.primary,
                                        size: 18,
                                      ),
                                      if (showSavedLabel) ...[
                                        const SizedBox(width: 5),
                                        Text(
                                          l10n.savedLibraryTitle,
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Create / Join Frosted-Glass Cards
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 680;
                        if (isWide) {
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: _buildCreateCard(context)),
                                const SizedBox(width: 14),
                                Expanded(child: _buildJoinCard(context)),
                              ],
                            ),
                          );
                        }
                        return _buildCompactMobileActionCard(context);
                      },
                    ),
                    const SizedBox(height: 14),

                    // Glass Tab Switcher + Add Schedule Button
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final compactAdd = constraints.maxWidth < 390;
                        return Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: AppGlassStyle.decoration(
                                  context,
                                  radius: 18,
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
                            if (_selectedTab == 1) ...[
                              const SizedBox(width: 8),
                              if (compactAdd)
                                Tooltip(
                                  message: l10n.addScheduleAction,
                                  child: SizedBox(
                                    width: 42,
                                    height: 42,
                                    child: IconButton.filledTonal(
                                      padding: EdgeInsets.zero,
                                      iconSize: 20,
                                      onPressed: () =>
                                          AddMeetingScheduleDialog.show(
                                            context,
                                          ),
                                      icon: const Icon(Icons.add_rounded),
                                    ),
                                  ),
                                )
                              else
                                FilledButton.tonalIcon(
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                  ),
                                  onPressed: () =>
                                      AddMeetingScheduleDialog.show(context),
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: Text(l10n.addScheduleAction),
                                ),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 8),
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

  Widget _buildCompactMobileActionCard(BuildContext context) {
    final l10n = S.of(context);
    return GlassSurface(
      radius: 20,
      blurSigma: 10,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: AppGlassStyle.decoration(
              context,
              radius: 15,
              withShadow: false,
              useGradient: false,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _GlassSegmentTab(
                    icon: Icons.add_circle_outline_rounded,
                    label: l10n.createMeetingAction,
                    selected: _mobileActionTab == 0,
                    onTap: () => setState(() => _mobileActionTab = 0),
                  ),
                ),
                Expanded(
                  child: _GlassSegmentTab(
                    icon: Icons.link_rounded,
                    label: l10n.joinMeetingAction,
                    selected: _mobileActionTab == 1,
                    onTap: () => setState(() => _mobileActionTab = 1),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: _mobileActionTab == 0
                ? KeyedSubtree(
                    key: const ValueKey('mobile_create'),
                    child: _buildCreateForm(context),
                  )
                : KeyedSubtree(
                    key: const ValueKey('mobile_join'),
                    child: _buildJoinForm(context),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateForm(BuildContext context) {
    final l10n = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _createTitleController,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _createAndStartMeeting(),
          decoration: InputDecoration(
            hintText: l10n.meetingNameHint,
            isDense: true,
            prefixIcon: const Icon(Icons.edit_outlined, size: 18),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 38,
              minHeight: 38,
            ),
          ),
        ),
        const SizedBox(height: 9),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 10),
          ),
          onPressed: _createAndStartMeeting,
          icon: const Icon(Icons.video_call_rounded, size: 18),
          label: Text(l10n.createMeetingAction),
        ),
      ],
    );
  }

  Widget _buildJoinForm(BuildContext context) {
    final l10n = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _joinInputController,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _joinByLinkOrCode(),
          decoration: InputDecoration(
            hintText: l10n.meetingLinkOrCodeHint,
            isDense: true,
            prefixIcon: const Icon(Icons.qr_code_2_rounded, size: 18),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 38,
              minHeight: 38,
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 38,
              minHeight: 38,
            ),
            suffixIcon: IconButton(
              onPressed: _pasteFromClipboard,
              icon: const Icon(Icons.content_paste_rounded, size: 17),
            ),
          ),
        ),
        const SizedBox(height: 9),
        FilledButton.tonalIcon(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 10),
          ),
          onPressed: _joinByLinkOrCode,
          icon: const Icon(Icons.login_rounded, size: 18),
          label: Text(l10n.joinMeetingAction),
        ),
      ],
    );
  }

  Widget _buildCreateCard(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return GlassSurface(
      radius: 20,
      blurSigma: 10,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: AppGlassStyle.pillDecoration(
                  context,
                  active: true,
                  radius: 11,
                ),
                child: Icon(
                  Icons.add_circle_outline_rounded,
                  color: scheme.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  l10n.createMeetingAction,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildCreateForm(context),
        ],
      ),
    );
  }

  Widget _buildJoinCard(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return GlassSurface(
      radius: 20,
      blurSigma: 10,
      useGradient: false,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: AppGlassStyle.pillDecoration(
                  context,
                  active: true,
                  radius: 11,
                ),
                child: Icon(
                  Icons.link_rounded,
                  color: scheme.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  l10n.joinMeetingAction,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildJoinForm(context),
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
          padding: EdgeInsets.fromLTRB(14, 0, 14, bottomPad),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final session = item.toSessionInfo();
              final dateStr =
                  '${item.joinedAt.year}-${item.joinedAt.month.toString().padLeft(2, '0')}-${item.joinedAt.day.toString().padLeft(2, '0')} '
                  '${item.joinedAt.hour.toString().padLeft(2, '0')}:${item.joinedAt.minute.toString().padLeft(2, '0')}';

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: AppGlassStyle.cardDecoration(context, radius: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: AppGlassStyle.pillDecoration(
                            context,
                            active: true,
                            radius: 11,
                          ),
                          child: Icon(
                            Icons.videocam_rounded,
                            color: scheme.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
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
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () =>
                              HiveHelper.deleteMeetingHistory(item.id),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: scheme.error,
                            size: 19,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _copyLink(session.shortLink),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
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
                              horizontal: 12,
                              vertical: 7,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () => _launchMeeting(session),
                          icon: const Icon(Icons.login_rounded, size: 16),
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
          padding: EdgeInsets.fromLTRB(14, 0, 14, bottomPad),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final session = item.toSessionInfo();
              final timeText = TimeOfDay(
                hour: item.hour,
                minute: item.minute,
              ).format(context);
              final summary = _formatScheduleSummary(item, l10n, isArabic);

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: AppGlassStyle.cardDecoration(context, radius: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: AppGlassStyle.pillDecoration(
                            context,
                            active: true,
                            radius: 11,
                          ),
                          child: Icon(
                            Icons.event_available_rounded,
                            color: scheme.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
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
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () =>
                              HiveHelper.deleteMeetingSchedule(item.id),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: scheme.error,
                            size: 19,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: AppGlassStyle.pillDecoration(
                                context,
                                active: true,
                                radius: 12,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 13,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    timeText,
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      fontSize: 11.5,
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: l10n.copyLinkAction,
                              visualDensity: VisualDensity.compact,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: () => _copyLink(session.shortLink),
                              icon: const Icon(Icons.copy_rounded, size: 17),
                            ),
                          ],
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () => _launchMeeting(session),
                          icon: const Icon(Icons.play_arrow_rounded, size: 17),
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
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: selected
            ? AppGlassStyle.pillDecoration(context, active: true, radius: 14)
            : BoxDecoration(borderRadius: BorderRadius.circular(14)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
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
        padding: const EdgeInsets.all(20),
        child: GlassSurface(
          radius: 20,
          blurSigma: 8,
          withShadow: false,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 36, color: scheme.primary.withValues(alpha: 0.8)),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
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
