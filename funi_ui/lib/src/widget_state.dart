import 'package:meta/meta.dart';

/// An interactive state of a widget, as a Flutter `WidgetState`.
///
/// The web renderer resolves the properties of a widget for each state the
/// browser gives to css (`:hover`, `:focus-visible`, `:active`, disabled,
/// selected, an error), one state at a time: a property that tells apart
/// two states at once (hovered and focused) gets the value of each alone.
enum WidgetState {
  /// The pointer is over the widget.
  hovered,

  /// The widget has the keyboard focus.
  focused,

  /// The widget is pressed.
  pressed,

  /// The widget is dragged.
  dragged,

  /// The widget is selected (a checked checkbox, a switch on).
  selected,

  /// Content scrolls under the widget.
  scrolledUnder,

  /// The widget does not respond.
  disabled,

  /// The widget has an error (a text field).
  error,
}

/// Resolves a value from the states of a widget.
typedef WidgetPropertyResolver<T> = T Function(Set<WidgetState> states);

/// A value that depends on the states of a widget, as a Flutter
/// `WidgetStateProperty`: [WidgetStatePropertyAll] for one value,
/// [WidgetStateProperty.resolveWith] for a function of the states.
abstract class WidgetStateProperty<T> {
  /// Const constructor for subclasses.
  const WidgetStateProperty();

  /// The value of the property for [states].
  T resolve(Set<WidgetState> states);

  /// A property computed by [callback] from the states.
  static WidgetStateProperty<T> resolveWith<T>(
    WidgetPropertyResolver<T> callback,
  ) => _WidgetStatePropertyWith<T>(callback);

  /// A property of [value] in every state (prefer
  /// [WidgetStatePropertyAll], as Flutter).
  static WidgetStateProperty<T> all<T>(T value) =>
      WidgetStatePropertyAll<T>(value);

  /// [value] itself when not a property, else resolved for [states].
  static T resolveAs<T>(T value, Set<WidgetState> states) {
    if (value is WidgetStateProperty<T>) {
      return value.resolve(states);
    }
    return value;
  }
}

class _WidgetStatePropertyWith<T> extends WidgetStateProperty<T> {
  const _WidgetStatePropertyWith(this._resolve);

  final WidgetPropertyResolver<T> _resolve;

  @override
  T resolve(Set<WidgetState> states) => _resolve(states);
}

/// A [WidgetStateProperty] of the same value in every state, as a Flutter
/// `WidgetStatePropertyAll`.
@immutable
class WidgetStatePropertyAll<T> extends WidgetStateProperty<T> {
  /// A property of [value] in every state.
  const WidgetStatePropertyAll(this.value);

  /// The value.
  final T value;

  @override
  T resolve(Set<WidgetState> states) => value;

  @override
  bool operator ==(Object other) =>
      other is WidgetStatePropertyAll<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'WidgetStatePropertyAll($value)';
}
