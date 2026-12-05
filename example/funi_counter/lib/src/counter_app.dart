import 'package:funi_demo_fonts/funi_demo_fonts.dart';
import 'package:funi_ui/funi_ui_material.dart';

/// The counter app (`MyApp` of the Flutter template).
class CounterApp extends StatelessWidget {
  /// The counter app.
  const CounterApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Funi Counter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        fontFamily: poppinsFontFamily,
      ),
      // The files of the font, served with the app.
      fonts: poppinsFonts,
      home: const CounterHomePage(title: 'Funi Counter Home Page'),
    );
  }
}

/// The home page (`MyHomePage` of the Flutter template).
class CounterHomePage extends StatefulWidget {
  /// The home page, with its app bar [title].
  const CounterHomePage({super.key, required this.title});

  /// The title of the app bar.
  final String title;

  @override
  State<CounterHomePage> createState() => _CounterHomePageState();
}

class _CounterHomePageState extends State<CounterHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
