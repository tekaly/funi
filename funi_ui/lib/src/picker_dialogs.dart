import 'date.dart';
import 'decoration.dart';
import 'foundation.dart';
import 'framework.dart';
import 'geometry.dart';
import 'icons.dart';
import 'input_decoration.dart';
import 'material_localizations.dart';
import 'media_query.dart';
import 'painting.dart';
import 'pickers.dart';
import 'primitives.dart';
import 'text_input.dart';
import 'theme.dart';
import 'time.dart';
import 'widgets.dart';

/// The content of a Material 3 date picker dialog, drawn with funi
/// widgets for a renderer without a picker of its own (html): Flutter's
/// portrait calendar, to the pixel (a header with the day selected, the
/// month with its days, the years, Cancel and OK).
///
/// [onDone] gets the day picked on OK, null on Cancel. The surface of the
/// dialog ([width] x [height], `surfaceContainerHigh`, a radius of 28) is
/// the renderer's.
///
/// Not Flutter's: the years are paged (18 a page, with the arrows of the
/// months) instead of scrolled, the first page where Flutter's scroll
/// starts (the year shown in the third row, the rows from the first year,
/// no empty row at the end), and there is no typed entry mode.
class DatePickerDialogBody extends StatefulWidget {
  /// Creates the content of the dialog of [request].
  const DatePickerDialogBody({
    super.key,
    required this.request,
    required this.onDone,
  });

  /// What [showDatePicker] asked.
  final DatePickerRequest request;

  /// Called with the day picked, null when cancelled.
  final ValueChanged<DateTime?> onDone;

  /// The width of the dialog.
  static const double width = 360;

  /// The height of the dialog.
  static const double height = 568;

  /// The years of a page of the year view.
  static const int yearsPerPage = 18;

  @override
  State<DatePickerDialogBody> createState() => _DatePickerDialogBodyState();
}

class _DatePickerDialogBodyState extends State<DatePickerDialogBody> {
  late DateTime? _selected = widget.request.initialDate;
  late DateTime _month = _monthOf(
    widget.request.initialDate ?? _clamp(widget.request.currentDate),
  );
  late DatePickerMode _mode = widget.request.initialDatePickerMode;

  /// The first year of the page of years shown.
  late int _yearPage = _pageOf(_month.year);

  static DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

  DateTime _clamp(DateTime date) {
    final request = widget.request;
    return date.isBefore(request.firstDate)
        ? request.firstDate
        : date.isAfter(request.lastDate)
        ? request.lastDate
        : date;
  }

  /// The first year of the picker, the first of its first row.
  int get _firstYear => widget.request.firstDate.year;

  /// The first year of the last page: its last row the last year's.
  int get _lastPage {
    final rows = (widget.request.lastDate.year - _firstYear + 3) ~/ 3;
    const pageRows = DatePickerDialogBody.yearsPerPage ~/ 3;
    return _firstYear + (rows > pageRows ? rows - pageRows : 0) * 3;
  }

  int _clampPage(int page) => page < _firstYear
      ? _firstYear
      : page > _lastPage
      ? _lastPage
      : page;

  /// The first year of the page of [year]: Flutter's scroll, the row of
  /// [year] third.
  int _pageOf(int year) =>
      _clampPage(_firstYear + ((year - _firstYear) ~/ 3 - 2) * 3);

  bool get _hasPrevious {
    final request = widget.request;
    return _mode == DatePickerMode.day
        ? _month.isAfter(_monthOf(request.firstDate))
        : _yearPage > _firstYear;
  }

  bool get _hasNext {
    final request = widget.request;
    return _mode == DatePickerMode.day
        ? _month.isBefore(_monthOf(request.lastDate))
        : _yearPage < _lastPage;
  }

  void _move(int delta) => setState(() {
    if (_mode == DatePickerMode.day) {
      _month = DateUtils.addMonthsToMonthDate(_month, delta);
    } else {
      _yearPage = _clampPage(
        _yearPage + delta * DatePickerDialogBody.yearsPerPage,
      );
    }
  });

  void _toggleMode() => setState(() {
    if (_mode == DatePickerMode.day) {
      _mode = DatePickerMode.year;
      _yearPage = _pageOf(_month.year);
    } else {
      _mode = DatePickerMode.day;
    }
  });

  void _selectYear(int year) => setState(() {
    _month = _monthOf(_clamp(DateTime(year, _month.month)));
    _mode = DatePickerMode.day;
  });

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final localizations = MaterialLocalizations.of(context);
    final selected = _selected;
    final line = Container(height: 1, color: scheme.outlineVariant);
    final subHeaderColor = scheme.onSurface.withValues(alpha: 0.6);
    return SizedBox(
      height: DatePickerDialogBody.height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The header: the help text, the day selected.
          SizedBox(
            height: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 24, right: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          request.helpText ?? localizations.datePickerHelpText,
                          style: textTheme.labelLarge.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 28),
                        Text(
                          selected == null
                              ? ''
                              : localizations.formatMediumDate(selected),
                          style: textTheme.headlineLarge.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                line,
              ],
            ),
          ),
          // The month shown (a tap: the years), the arrows.
          SizedBox(
            height: 52,
            child: Row(
              children: [
                const SizedBox(width: 16),
                Expanded(
                  child: Semantics(
                    label: localizations.selectYearSemanticsLabel,
                    child: InkWell(
                      onTap: _toggleMode,
                      child: SizedBox(
                        height: 52,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  localizations.formatMonthYear(_month),
                                  style: textTheme.titleSmall.copyWith(
                                    color: subHeaderColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(
                                _mode == DatePickerMode.year
                                    ? Icons.arrow_drop_up
                                    : Icons.arrow_drop_down,
                                color: subHeaderColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 108,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: _hasPrevious ? () => _move(-1) : null,
                        tooltip: localizations.previousMonthTooltip,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      IconButton(
                        onPressed: _hasNext ? () => _move(1) : null,
                        tooltip: localizations.nextMonthTooltip,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
          SizedBox(
            height: 336,
            child: _mode == DatePickerMode.day
                ? _days(context)
                : _years(context),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => widget.onDone(null),
                    child: Text(
                      request.cancelText ?? localizations.cancelButtonLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => widget.onDone(_selected),
                    child: Text(
                      request.confirmText ?? localizations.okButtonLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The letters of the days, then the weeks of the month: seven rows of
  /// 48.
  Widget _days(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final weekdayStyle = theme.textTheme.bodyLarge.copyWith(
      color: theme.colorScheme.onSurface,
    );
    final offset = DateUtils.firstDayOffset(
      _month.year,
      _month.month,
      localizations,
    );
    final count = DateUtils.getDaysInMonth(_month.year, _month.month);
    Widget cell(Widget? child) => Expanded(
      child: SizedBox(height: 48, child: Center(child: child)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < DateTime.daysPerWeek; i++)
                cell(
                  Text(
                    localizations.narrowWeekdays[(localizations
                                .firstDayOfWeekIndex +
                            i) %
                        DateTime.daysPerWeek],
                    style: weekdayStyle,
                  ),
                ),
            ],
          ),
          for (var row = 0; row * DateTime.daysPerWeek < offset + count; row++)
            Row(
              children: [
                for (var i = 0; i < DateTime.daysPerWeek; i++)
                  switch (row * DateTime.daysPerWeek + i - offset + 1) {
                    final day when day >= 1 && day <= count => cell(
                      _day(context, DateTime(_month.year, _month.month, day)),
                    ),
                    _ => cell(null),
                  },
              ],
            ),
        ],
      ),
    );
  }

  /// A day: a circle of 40 in its cell, filled when selected, outlined
  /// today.
  Widget _day(BuildContext context, DateTime day) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final selected = DateUtils.isSameDay(day, _selected);
    final today = DateUtils.isSameDay(day, widget.request.currentDate);
    final enabled = widget.request.isSelectable(day);
    final rest = selected
        ? scheme.onPrimary
        : today
        ? scheme.primary
        : scheme.onSurface;
    final foreground = enabled ? rest : rest.withValues(alpha: 0.38);
    final radius = BorderRadius.circular(20);
    final circle = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: selected ? scheme.primary : null,
        border: today ? Border.all(color: foreground) : null,
        borderRadius: radius,
      ),
      child: Center(
        child: Text(
          localizations.formatDecimal(day.day),
          style: theme.textTheme.bodyLarge.copyWith(color: foreground),
        ),
      ),
    );
    return Semantics(
      label: '${day.day}, ${localizations.formatFullDate(day)}',
      child: enabled
          ? InkWell(
              borderRadius: radius,
              onTap: () => setState(() => _selected = day),
              child: circle,
            )
          : circle,
    );
  }

  /// A page of years: six rows of three, between two lines.
  Widget _years(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final request = widget.request;
    final line = Container(height: 1, color: scheme.outlineVariant);
    const perPage = DatePickerDialogBody.yearsPerPage;
    Widget year(int year) {
      if (year < request.firstDate.year || year > request.lastDate.year) {
        return const SizedBox();
      }
      // Flutter's: the year of the month shown.
      final selected = year == _month.year;
      final current = year == request.currentDate.year;
      final foreground = selected
          ? scheme.onPrimary
          : current
          ? scheme.primary
          : scheme.onSurfaceVariant;
      final radius = BorderRadius.circular(18);
      return InkWell(
        borderRadius: radius,
        onTap: () => _selectYear(year),
        child: Container(
          width: 72,
          height: 36,
          decoration: BoxDecoration(
            color: selected ? scheme.primary : null,
            border: current ? Border.all(color: foreground) : null,
            borderRadius: radius,
          ),
          child: Center(
            child: Text(
              '$year',
              style: theme.textTheme.bodyLarge.copyWith(color: foreground),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 8, child: Column(children: [const Spacer(), line])),
        for (var row = 0; row * 3 < perPage; row++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: Center(child: year(_yearPage + row * 3 + i)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        SizedBox(height: 16, child: Center(child: line)),
      ],
    );
  }
}

/// The content of a Material 3 time picker dialog, drawn with funi widgets
/// for a renderer without a picker of its own (html): the input mode of
/// Flutter's (two fields, hour and minute, and AM / PM where the locale
/// writes the time on 12 hours), to the pixel.
///
/// [onDone] gets the time on OK, null on Cancel. The surface of the dialog
/// ([widthOf] x [height]) is the renderer's.
///
/// Not Flutter's: no dial, and a focused field keeps its fill (Flutter's
/// takes the primary container).
class TimePickerDialogBody extends StatefulWidget {
  /// Creates the content of the dialog of [request].
  const TimePickerDialogBody({
    super.key,
    required this.request,
    required this.onDone,
  });

  /// What [showTimePicker] asked.
  final TimePickerRequest request;

  /// Called with the time picked, null when cancelled.
  final ValueChanged<TimeOfDay?> onDone;

  /// The height of the dialog.
  static const double height = 264;

  /// The width of the dialog: 328 with AM / PM, 296 on 24 hours.
  static double widthOf(BuildContext context) =>
      _uses12Hours(context) ? 328 : 296;

  static bool _uses12Hours(BuildContext context) =>
      hourFormat(
        of: MaterialLocalizations.of(context).timeOfDayFormat(
          alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
        ),
      ) ==
      HourFormat.h;

  @override
  State<TimePickerDialogBody> createState() => _TimePickerDialogBodyState();
}

class _TimePickerDialogBodyState extends State<TimePickerDialogBody> {
  TextEditingController? _hour;
  final _minute = TextEditingController();
  late DayPeriod _period = widget.request.initialTime.period;
  var _invalid = false;

  @override
  void dispose() {
    _hour?.dispose();
    _minute.dispose();
    super.dispose();
  }

  /// Digits only, two at most.
  void _digits(TextEditingController controller) {
    final text = controller.text;
    final digits = text.replaceAll(RegExp('[^0-9]'), '');
    final clean = digits.length > 2 ? digits.substring(0, 2) : digits;
    if (clean != text) {
      controller.text = clean;
    }
    if (_invalid) {
      setState(() => _invalid = false);
    }
  }

  void _ok(bool uses12Hours) {
    final hour = int.tryParse(_hour!.text);
    final minute = int.tryParse(_minute.text);
    final validHour =
        hour != null &&
        (uses12Hours ? hour >= 1 && hour <= 12 : hour >= 0 && hour <= 23);
    if (!validHour || minute == null || minute < 0 || minute > 59) {
      setState(() => _invalid = true);
      return;
    }
    widget.onDone(
      TimeOfDay(
        hour: uses12Hours
            ? hour % TimeOfDay.hoursPerPeriod +
                  (_period == DayPeriod.pm ? TimeOfDay.hoursPerPeriod : 0)
            : hour,
        minute: minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final localizations = MaterialLocalizations.of(context);
    final alwaysUse24HourFormat = MediaQuery.alwaysUse24HourFormatOf(context);
    final uses12Hours = TimePickerDialogBody._uses12Hours(context);
    final hour = _hour ??= () {
      _minute.text = localizations.formatMinute(request.initialTime);
      return TextEditingController(
        text: localizations.formatHour(
          request.initialTime,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
        ),
      );
    }();
    final labelStyle = textTheme.bodySmall.copyWith(color: scheme.onSurface);

    Widget field(TextEditingController controller, {bool autofocus = false}) {
      const radius = BorderRadius.all(Radius.circular(8));
      final border = OutlineInputBorder(
        borderRadius: radius,
        borderSide: _invalid
            ? BorderSide(color: scheme.error, width: 2)
            : const BorderSide(color: Color(0x00000000)),
      );
      return TextField(
        controller: controller,
        autofocus: autofocus,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        // A line of 52 (the 52.2 of the theme, as Flutter lays it out).
        style: textTheme.displayMedium.copyWith(
          color: scheme.onSurface,
          height: 52 / 45,
        ),
        onChanged: (_) => _digits(controller),
        onSubmitted: (_) => _ok(uses12Hours),
        decoration: InputDecoration(
          filled: true,
          fillColor: scheme.surfaceContainerHighest,
          // The 52 of the text and 20: Flutter's field of 72.
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: border,
          enabledBorder: border,
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(
              color: _invalid ? scheme.error : scheme.primary,
              width: 2,
            ),
          ),
        ),
      );
    }

    Widget period(DayPeriod value, String label) {
      final selected = _period == value;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _period = value),
          child: Container(
            color: selected ? scheme.tertiaryContainer : null,
            child: Center(
              child: Text(
                label,
                style: textTheme.titleMedium.copyWith(
                  color: selected
                      ? scheme.onTertiaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: TimePickerDialogBody.height,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              request.helpText ?? localizations.timePickerInputHelpText,
              style: textTheme.bodyMedium.copyWith(color: scheme.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: field(hour, autofocus: true)),
                SizedBox(
                  width: 24,
                  height: 72,
                  child: Center(
                    child: Text(
                      ':',
                      style: textTheme.displayLarge.copyWith(
                        color: scheme.onSurface,
                        height: 1,
                      ),
                    ),
                  ),
                ),
                Expanded(child: field(_minute)),
                if (uses12Hours) ...[
                  const SizedBox(width: 12),
                  Container(
                    width: 52,
                    height: 72,
                    decoration: BoxDecoration(
                      border: Border.all(color: scheme.outline),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          period(
                            DayPeriod.am,
                            localizations.anteMeridiemAbbreviation,
                          ),
                          // The borders of Flutter's two halves.
                          Container(height: 2, color: scheme.outline),
                          period(
                            DayPeriod.pm,
                            localizations.postMeridiemAbbreviation,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 16,
              child: _invalid
                  ? Text(
                      request.errorInvalidText ??
                          localizations.invalidTimeLabel,
                      style: textTheme.bodySmall.copyWith(color: scheme.error),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Text(
                            request.hourLabelText ??
                                localizations.timePickerHourLabel,
                            style: labelStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Text(
                            request.minuteLabelText ??
                                localizations.timePickerMinuteLabel,
                            style: labelStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (uses12Hours) const SizedBox(width: 64),
                      ],
                    ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => widget.onDone(null),
                  child: Text(
                    request.cancelText ?? localizations.cancelButtonLabel,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _ok(uses12Hours),
                  child: Text(
                    request.confirmText ?? localizations.okButtonLabel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
