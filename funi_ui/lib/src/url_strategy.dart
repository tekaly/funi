/// How a router app (`MaterialApp.router`) writes its route in the url of a
/// web page, as Flutter web's url strategies; given to the `runApp` of a
/// renderer.
///
/// The page can enforce one whatever the app asks for:
/// `?url-strategy=hash` (or `path`) in its url, then a
/// `<meta name="url-strategy" content="hash">` (what a host can write in
/// the page it serves: path where it serves the page for every path,
/// hash elsewhere).
enum FuniUrlStrategy {
  /// `/#/news`: Flutter's default, any server.
  hash,

  /// `/news`: a server serving the page for every path, a `<base href>`
  /// in the page (its folder on the server).
  path,
}
