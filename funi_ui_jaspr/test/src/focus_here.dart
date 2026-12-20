import 'package:universal_web/web.dart' as web;

/// Whether the frame of this suite has the focus now, so that a check of
/// what has it tells something; false prints why the check is skipped.
///
/// The suites of `dart test -p chrome` run at the same time, each in a
/// frame of one Chrome page, and only one frame has the focus. When
/// another suite takes it during an await of this one, Chrome forgets what
/// was focused here: the body has it, and the check would fail for a
/// reason that is not the test's. A `focus()` of this frame brings the
/// focus back: a check in the same turn as its `focus()` needs no guard.
bool focusHere() {
  if (web.document.hasFocus()) {
    return true;
  }
  // ignore: avoid_print
  print('The focus was taken by another suite: a check of it skipped.');
  return false;
}
