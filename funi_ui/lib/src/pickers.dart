import 'package:meta/meta.dart';

import 'animation.dart' show Curve;
import 'date.dart';
import 'foundation.dart';
import 'framework.dart';
import 'material_localizations.dart';
import 'rendering.dart';
import 'time.dart';

/// How a time picker starts, as a Flutter `TimePickerEntryMode`.
enum TimePickerEntryMode {
  /// A clock dial, with a button to type the time instead.
  dial,

  /// Two text fields, with a button to show the dial instead.
  input,

  /// A dial only.
  dialOnly,

  /// Text fields only.
  inputOnly,
}

/// What [showDatePicker] asks its renderer.
@immutable
class DatePickerRequest {
  /// Creates a request (see [showDatePicker]); the dates are days, without
  /// a time.
  const DatePickerRequest({
    this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.currentDate,
    this.initialEntryMode = DatePickerEntryMode.calendar,
    this.selectableDayPredicate,
    this.helpText,
    this.cancelText,
    this.confirmText,
    this.barrierDismissible = true,
    this.initialDatePickerMode = DatePickerMode.day,
    this.errorFormatText,
    this.errorInvalidText,
    this.fieldHintText,
    this.fieldLabelText,
  });

  /// The day selected first, none when null.
  final DateTime? initialDate;

  /// The first day that can be picked.
  final DateTime firstDate;

  /// The last day that can be picked.
  final DateTime lastDate;

  /// Today, shown with an outline.
  final DateTime currentDate;

  /// A calendar or a text field first.
  final DatePickerEntryMode initialEntryMode;

  /// The days that can be picked, all when null.
  final SelectableDayPredicate? selectableDayPredicate;

  /// The text above the date (`Select date`).
  final String? helpText;

  /// The label of the cancel button.
  final String? cancelText;

  /// The label of the confirm button.
  final String? confirmText;

  /// Whether a tap outside the dialog closes it.
  final bool barrierDismissible;

  /// The days or the years first.
  final DatePickerMode initialDatePickerMode;

  /// The error of a text that is not a date.
  final String? errorFormatText;

  /// The error of a date that cannot be picked.
  final String? errorInvalidText;

  /// The hint of the text field.
  final String? fieldHintText;

  /// The label of the text field.
  final String? fieldLabelText;

  /// Whether [day] can be picked: between [firstDate] and [lastDate], and
  /// accepted by [selectableDayPredicate].
  bool isSelectable(DateTime day) =>
      !day.isBefore(firstDate) &&
      !day.isAfter(lastDate) &&
      (selectableDayPredicate == null || selectableDayPredicate!(day));
}

/// What [showTimePicker] asks its renderer.
@immutable
class TimePickerRequest {
  /// Creates a request (see [showTimePicker]).
  const TimePickerRequest({
    required this.initialTime,
    this.initialEntryMode = TimePickerEntryMode.dial,
    this.helpText,
    this.cancelText,
    this.confirmText,
    this.errorInvalidText,
    this.hourLabelText,
    this.minuteLabelText,
    this.barrierDismissible = true,
  });

  /// The time shown first.
  final TimeOfDay initialTime;

  /// A dial or text fields first.
  final TimePickerEntryMode initialEntryMode;

  /// The text above the time (`Select time`, `Enter time`).
  final String? helpText;

  /// The label of the cancel button.
  final String? cancelText;

  /// The label of the confirm button.
  final String? confirmText;

  /// The error of a time that is not one.
  final String? errorInvalidText;

  /// The label of the hour field.
  final String? hourLabelText;

  /// The label of the minute field.
  final String? minuteLabelText;

  /// Whether a tap outside the dialog closes it.
  final bool barrierDismissible;
}

/// What the [BuildContext] of a renderer answers beyond a build: the calls
/// that need the platform (a picker over the app, Material's own strings).
/// Each renderer implements it on its contexts; app code calls
/// [showDatePicker], [showTimePicker] and [MaterialLocalizations.of].
abstract interface class PlatformBuildContext implements BuildContext {
  /// Material's strings and formats for the locale of this context.
  MaterialLocalizations get materialLocalizations;

  /// Shows a date picker over the app; the day picked, null when
  /// dismissed.
  Future<DateTime?> showDatePicker(DatePickerRequest request);

  /// Shows a time picker over the app; the time picked, null when
  /// dismissed.
  Future<TimeOfDay?> showTimePicker(TimePickerRequest request);

  /// The box of what the widget of this context built, null when it has
  /// none (not in the tree, nothing laid out): what
  /// `context.findRenderObject()` returns.
  RenderObject? get renderObject;

  /// Scrolls the scroll views around the widget of this context until it
  /// shows: what `Scrollable.ensureVisible` does.
  Future<void> ensureVisible({
    required double alignment,
    required Duration duration,
    required Curve curve,
  });
}

PlatformBuildContext _platform(BuildContext context, String call) {
  if (context is PlatformBuildContext) {
    return context;
  }
  throw FlutterError(
    '$call needs the context of a widget in a funi app, got '
    '${context.runtimeType}.',
  );
}

/// Shows a Material date picker over the app, as Flutter's
/// `showDatePicker`: the day picked between [firstDate] and [lastDate]
/// (and accepted by [selectableDayPredicate]), null when the dialog is
/// dismissed.
///
/// ```dart
/// final day = await showDatePicker(
///   context: context,
///   initialDate: arrival,
///   firstDate: DateTime(2027, 7, 7),
///   lastDate: DateTime(2027, 7, 11),
/// );
/// if (day != null && mounted) {
///   setState(() => arrival = day);
/// }
/// ```
///
/// Flutter shows its own dialog (calendar, typed date, landscape layout);
/// html a calendar drawn the same way ([DatePickerDialogBody]), in a
/// `<dialog>`.
Future<DateTime?> showDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
  SelectableDayPredicate? selectableDayPredicate,
  String? helpText,
  String? cancelText,
  String? confirmText,
  bool barrierDismissible = true,
  DatePickerMode initialDatePickerMode = DatePickerMode.day,
  String? errorFormatText,
  String? errorInvalidText,
  String? fieldHintText,
  String? fieldLabelText,
}) {
  final initial = initialDate == null ? null : DateUtils.dateOnly(initialDate);
  final first = DateUtils.dateOnly(firstDate);
  final last = DateUtils.dateOnly(lastDate);
  assert(
    !last.isBefore(first),
    'lastDate $last must be on or after firstDate $first.',
  );
  assert(
    initial == null || !initial.isBefore(first),
    'initialDate $initial must be on or after firstDate $first.',
  );
  assert(
    initial == null || !initial.isAfter(last),
    'initialDate $initial must be on or before lastDate $last.',
  );
  assert(
    selectableDayPredicate == null ||
        initial == null ||
        selectableDayPredicate(initial),
    'Provided initialDate $initial must satisfy provided '
    'selectableDayPredicate.',
  );
  return _platform(context, 'showDatePicker').showDatePicker(
    DatePickerRequest(
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      currentDate: DateUtils.dateOnly(currentDate ?? DateTime.now()),
      initialEntryMode: initialEntryMode,
      selectableDayPredicate: selectableDayPredicate,
      helpText: helpText,
      cancelText: cancelText,
      confirmText: confirmText,
      barrierDismissible: barrierDismissible,
      initialDatePickerMode: initialDatePickerMode,
      errorFormatText: errorFormatText,
      errorInvalidText: errorInvalidText,
      fieldHintText: fieldHintText,
      fieldLabelText: fieldLabelText,
    ),
  );
}

/// Shows a Material time picker over the app, as Flutter's
/// `showTimePicker`: the time picked, null when the dialog is dismissed.
///
/// ```dart
/// final time = await showTimePicker(
///   context: context,
///   initialTime: const TimeOfDay(hour: 18, minute: 0),
/// );
/// ```
///
/// Flutter shows its own dialog (a dial, or two fields); html the two
/// fields ([TimePickerDialogBody]) in a `<dialog>`, whatever
/// [initialEntryMode].
Future<TimeOfDay?> showTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  TimePickerEntryMode initialEntryMode = TimePickerEntryMode.dial,
  String? cancelText,
  String? confirmText,
  String? helpText,
  String? errorInvalidText,
  String? hourLabelText,
  String? minuteLabelText,
  bool barrierDismissible = true,
}) => _platform(context, 'showTimePicker').showTimePicker(
  TimePickerRequest(
    initialTime: initialTime,
    initialEntryMode: initialEntryMode,
    helpText: helpText,
    cancelText: cancelText,
    confirmText: confirmText,
    errorInvalidText: errorInvalidText,
    hourLabelText: hourLabelText,
    minuteLabelText: minuteLabelText,
    barrierDismissible: barrierDismissible,
  ),
);
