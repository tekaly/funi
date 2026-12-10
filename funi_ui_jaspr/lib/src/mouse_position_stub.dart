import 'package:universal_web/web.dart' as web;

/// The `clientX` of [event] (on the VM: the stub's).
double mouseClientX(web.MouseEvent event) => event.clientX.toDouble();

/// The `clientY` of [event] (on the VM: the stub's).
double mouseClientY(web.MouseEvent event) => event.clientY.toDouble();
