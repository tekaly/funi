import 'dart:async';

import 'package:meta/meta.dart';

/// Signature of callbacks that have no arguments and return no data.
typedef VoidCallback = void Function();

/// Signature of callbacks reporting a new [value].
typedef ValueChanged<T> = void Function(T value);

/// Identifies a widget among its siblings, as in Flutter.
///
/// A renderer maps it to a key of its own (Flutter `ValueKey`, jaspr
/// `ValueKey`), so a keyed widget keeps its state when it moves.
@immutable
abstract class Key {
  /// Const constructor for subclasses.
  const Key();
}

/// A [Key] that uses a [value] of type [T] to identify itself.
class ValueKey<T> extends Key {
  /// Creates a key that delegates its [operator==] to the given [value].
  const ValueKey(this.value);

  /// The value to which this key delegates its [operator==].
  final T value;

  @override
  bool operator ==(Object other) =>
      other is ValueKey<T> &&
      other.runtimeType == runtimeType &&
      other.value == value;

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() => '[<$value>]';
}

/// An object that notifies its listeners of a change, as a Flutter
/// `Listenable`.
abstract class Listenable {
  /// Const constructor for subclasses.
  const Listenable();

  /// Calls [listener] on each change.
  void addListener(VoidCallback listener);

  /// Stops calling [listener].
  void removeListener(VoidCallback listener);
}

/// A [Listenable] that notifies its listeners when told to, as a Flutter
/// `ChangeNotifier`: extend it or mix it in (a router delegate, a
/// controller).
mixin class ChangeNotifier implements Listenable {
  final _listeners = <VoidCallback>[];

  /// Whether a listener is registered.
  @protected
  bool get hasListeners => _listeners.isNotEmpty;

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  /// Releases the listeners.
  @mustCallSuper
  void dispose() => _listeners.clear();

  /// Calls the listeners (a listener removed by an earlier one is not
  /// called).
  @protected
  void notifyListeners() {
    for (final listener in List.of(_listeners)) {
      if (_listeners.contains(listener)) {
        listener();
      }
    }
  }
}

/// A future whose value is available at once, as a Flutter
/// `SynchronousFuture`: its [then] calls back synchronously, so a parser or
/// a router delegate that knows the answer does not delay the first build.
class SynchronousFuture<T> implements Future<T> {
  /// Creates a future completed with [_value].
  SynchronousFuture(this._value);

  final T _value;

  @override
  Stream<T> asStream() {
    final controller = StreamController<T>()
      ..add(_value)
      ..close();
    return controller.stream;
  }

  @override
  Future<T> catchError(Function onError, {bool Function(Object error)? test}) =>
      Completer<T>().future;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) {
    final result = onValue(_value);
    if (result is Future<R>) {
      return result;
    }
    return SynchronousFuture<R>(result);
  }

  @override
  Future<T> timeout(Duration timeLimit, {FutureOr<T> Function()? onTimeout}) =>
      Future<T>.value(_value).timeout(timeLimit, onTimeout: onTimeout);

  @override
  Future<T> whenComplete(FutureOr<dynamic> Function() action) {
    try {
      final result = action();
      if (result is Future) {
        return result.then<T>((_) => _value);
      }
      return this;
    } catch (error, stackTrace) {
      return Future<T>.error(error, stackTrace);
    }
  }
}

/// An error of the framework or of generated code, as a Flutter
/// `FlutterError` (gen-l10n throws one for an unsupported locale).
class FlutterError extends Error {
  /// Creates an error with [message].
  FlutterError(this.message);

  /// What went wrong.
  final String message;

  @override
  String toString() => message;
}

/// A value whose changes are listened to, as a Flutter `ValueListenable`.
abstract interface class ValueListenable<T> implements Listenable {
  /// The current value.
  T get value;
}

/// A value notifying its listeners when it changes, as a Flutter
/// `ValueNotifier` (`==` decides).
class ValueNotifier<T> extends ChangeNotifier implements ValueListenable<T> {
  /// Creates a notifier of [value].
  ValueNotifier(this._value);

  T _value;

  @override
  T get value => _value;

  set value(T newValue) {
    if (_value == newValue) {
      return;
    }
    _value = newValue;
    notifyListeners();
  }

  @override
  String toString() => 'ValueNotifier<$T>($value)';
}
