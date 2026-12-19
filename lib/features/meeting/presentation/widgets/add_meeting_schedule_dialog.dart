import 'package:flutter/material.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/generated/l10n.dart';

/// Frosted-glass dialog to create a scheduled meeting with Weekly, Monthly,
/// or Specific Yearly Dates recurrence.
class AddMeetingScheduleDialog extends StatefulWidget {
  const AddMeetingScheduleDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const AddMeetingScheduleDialog(),
    );
  }

  @override
  State<AddMeetingScheduleDialog> createState() =>
      _AddMeetingScheduleDialogState();
}

class _AddMeetingScheduleDialogState extends State<AddMeetingScheduleDialog> {
  final TextEditingController _titleController = TextEditingController();
  TimeOfDay _time = TimeOfDay.now();
  MeetingRecurrenceType _recurrence = MeetingRecurrenceType.weekly;
  final Set<int> _weekdays = {DateTime.saturday, DateTime.tuesday};
  final Set<int> _monthDays = {1, 15};
  final List<DateTime> _yearlyDates = [];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) {
      setState(() => _time = picked);
    }
  }

  Future<void> _pickYearlyDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, 1, 1),
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (picked == null || !mounted) return;
    final exists = _yearlyDates.any(
      (d) => d.year == picked.year && d.month == picked.month && d.day == picked.day,
    );
    if (!exists) {
      setState(() {
        _yearlyDates.add(picked);
        _yearlyDates.sort();
      });
    }
  }

  String _formatDateIso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    final l10n = S.of(context);
    final title = _titleController.text.trim();
    final hasSelection = switch (_recurrence) {
      MeetingRecurrenceType.weekly => _weekdays.isNotEmpty,
      MeetingRecurrenceType.monthly => _monthDays.isNotEmpty,
      MeetingRecurrenceType.yearlyDates => _yearlyDates.isNotEmpty,
    };
    if (title.isEmpty || !hasSelection) {
      ShowMessage.error(l10n.scheduleValidationError);
      return;
    }

    final model = MeetingScheduleModel(
      id: MeetingSessionInfo.generateShortId(),
      title: title,
      password: MeetingSessionInfo.generateShortPassword(),
      hour: _time.hour,
      minute: _time.minute,
      recurrenceIndex: _recurrence.index,
      weekdays: _weekdays.toList()..sort(),
      monthDays: _monthDays.toList()..sort(),
      yearlyDates: _yearlyDates.map(_formatDateIso).toList(),
    );

    await HiveHelper.addMeetingSchedule(model);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final weekdayLabels = isArabic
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

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: GlassSurface(
          radius: 24,
          blurSigma: 10,
          tintOpacity: 1.05,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.event_repeat_rounded,
                        size: 19,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        l10n.addScheduleAction,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, size: 19),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: l10n.meetingNameLabel,
                    hintText: l10n.meetingNameHint,
                    prefixIcon: const Icon(Icons.title_rounded, size: 19),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pickTime,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: AppGlassStyle.pillDecoration(
                      context,
                      radius: 14,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.pickTimeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        Text(
                          _time.format(context),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 13.5,
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _RecurrenceChip(
                      label: l10n.recurrenceWeekly,
                      selected: _recurrence == MeetingRecurrenceType.weekly,
                      onTap: () => setState(
                        () => _recurrence = MeetingRecurrenceType.weekly,
                      ),
                    ),
                    _RecurrenceChip(
                      label: l10n.recurrenceMonthly,
                      selected: _recurrence == MeetingRecurrenceType.monthly,
                      onTap: () => setState(
                        () => _recurrence = MeetingRecurrenceType.monthly,
                      ),
                    ),
                    _RecurrenceChip(
                      label: l10n.recurrenceYearlyDates,
                      selected:
                          _recurrence == MeetingRecurrenceType.yearlyDates,
                      onTap: () => setState(
                        () => _recurrence = MeetingRecurrenceType.yearlyDates,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_recurrence == MeetingRecurrenceType.weekly) ...[
                  Text(
                    l10n.selectWeekdaysLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: weekdayLabels.entries.map((entry) {
                      final selected = _weekdays.contains(entry.key);
                      return FilterChip(
                        label: Text(entry.value),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _weekdays.add(entry.key);
                            } else {
                              _weekdays.remove(entry.key);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ] else if (_recurrence == MeetingRecurrenceType.monthly) ...[
                  Text(
                    l10n.selectMonthDaysLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(31, (i) {
                      final day = i + 1;
                      final selected = _monthDays.contains(day);
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          setState(() {
                            if (selected) {
                              _monthDays.remove(day);
                            } else {
                              _monthDays.add(day);
                            }
                          });
                        },
                        child: Container(
                          width: 36,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: AppGlassStyle.pillDecoration(
                            context,
                            active: selected,
                            radius: 10,
                          ),
                          child: Text(
                            '$day',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.selectYearDatesLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _pickYearlyDate,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(l10n.addDateAction),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_yearlyDates.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _yearlyDates.map((d) {
                        return Chip(
                          label: Text(_formatDateIso(d)),
                          onDeleted: () => setState(() => _yearlyDates.remove(d)),
                        );
                      }).toList(),
                    ),
                ],
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded, size: 19),
                  label: Text(l10n.saveScheduleAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecurrenceChip extends StatelessWidget {
  const _RecurrenceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: AppGlassStyle.pillDecoration(
          context,
          active: selected,
          radius: 16,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

