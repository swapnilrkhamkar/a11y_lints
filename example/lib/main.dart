// An app with one instance of each issue that a11y_lints reports, on the
// "Problems" tab, and the accessible version on the "Fixed" tab.
//
// Open this file in your IDE to see the diagnostics and try the quick fixes.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // locked_orientation: people whose device is mounted in landscape can't use
  // the app. Fixed: allow both, for example with DeviceOrientation.values.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'a11y_lints example',
      // restricted_text_scaling: text can't grow past 130%.
      // Fixed: maxScaleFactor: 2.0, with layouts tested at that size.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: child ?? const SizedBox.shrink(),
      ),
      home: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('a11y_lints'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Problems'),
                Tab(text: 'Fixed'),
              ],
            ),
          ),
          body: const TabBarView(children: [Problems(), Fixed()]),
        ),
      ),
    );
  }
}

const String _photoUrl = 'https://example.com/team.jpg';

Widget _photoError(BuildContext context, Object error, StackTrace? stack) =>
    const SizedBox(height: 80);

/// One instance of each issue. Every commented widget is reported.
class Problems extends StatefulWidget {
  const Problems({super.key});

  @override
  State<Problems> createState() => _ProblemsState();
}

class _ProblemsState extends State<Problems> {
  bool _remember = false;

  void _toggle(bool? value) => setState(() => _remember = value ?? false);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // missing_button_label: announced only as "button".
        IconButton(onPressed: () {}, icon: const Icon(Icons.share)),

        // missing_image_label: announced as an unlabeled image.
        Image.network(_photoUrl, errorBuilder: _photoError),

        // missing_gesture_label: a tappable icon with nothing to announce.
        GestureDetector(onTap: () {}, child: const Icon(Icons.favorite)),

        // missing_gesture_label: a tappable color swatch with no content at
        // all.
        GestureDetector(
          onTap: () {},
          child: Container(width: 48, height: 48, color: Colors.teal),
        ),

        // missing_control_label: announced as "switch, off", without its text.
        Row(
          children: [
            const Text('Notifications'),
            Switch(value: _remember, onChanged: _toggle),
          ],
        ),

        // excluded_interactive_semantics: the checkbox can't be reached with
        // a screen reader.
        ExcludeSemantics(
          child: CheckboxListTile(
            title: const Text('Remember me'),
            value: _remember,
            onChanged: _toggle,
          ),
        ),

        // hint_text_without_label: the field loses its name as you type.
        const TextField(decoration: InputDecoration(hintText: 'Email')),

        // small_tap_target: a 32×32 tap area.
        SizedBox(
          width: 32,
          height: 32,
          child: IconButton(
            tooltip: 'Delete',
            onPressed: () {},
            icon: const Icon(Icons.delete),
          ),
        ),

        // shrink_wrapped_tap_target: the chip loses the padding that makes its
        // tap target 48×48.
        FilterChip(
          label: const Text('Subscribe'),
          selected: _remember,
          onSelected: _toggle,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),

        // redundant_semantic_role: read as "Settings button, button".
        IconButton(
          tooltip: 'Settings button',
          onPressed: () {},
          icon: const Icon(Icons.settings),
        ),
      ],
    );
  }
}

/// The accessible version of each widget in [Problems].
class Fixed extends StatefulWidget {
  const Fixed({super.key});

  @override
  State<Fixed> createState() => _FixedState();
}

class _FixedState extends State<Fixed> {
  bool _remember = false;

  void _toggle(bool? value) => setState(() => _remember = value ?? false);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        IconButton(
          tooltip: 'Share',
          onPressed: () {},
          icon: const Icon(Icons.share),
        ),
        Image.network(
          _photoUrl,
          semanticLabel: 'The team at the 2026 offsite',
          errorBuilder: _photoError,
        ),
        IconButton(
          tooltip: 'Add to favorites',
          onPressed: () {},
          icon: const Icon(Icons.favorite),
        ),
        Semantics(
          label: 'Teal',
          button: true,
          child: GestureDetector(
            onTap: () {},
            child: Container(width: 48, height: 48, color: Colors.teal),
          ),
        ),
        SwitchListTile(
          title: const Text('Notifications'),
          value: _remember,
          onChanged: _toggle,
        ),
        CheckboxListTile(
          title: const Text('Remember me'),
          value: _remember,
          onChanged: _toggle,
        ),
        const TextField(
          decoration: InputDecoration(
            labelText: 'Email',
            hintText: 'ada@example.com',
          ),
        ),
        IconButton(
          tooltip: 'Delete',
          onPressed: () {},
          icon: const Icon(Icons.delete),
        ),
        FilterChip(
          label: const Text('Subscribe'),
          selected: _remember,
          onSelected: _toggle,
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () {},
          icon: const Icon(Icons.settings),
        ),
      ],
    );
  }
}
