import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';

/// The Material 3 dropdown menu: a pick told, its text typed to filter
/// a longer list, a controller with a helper and an error, the widths (its
/// widest entry, fixed, the parent's), a disabled one.
class DropdownMenuDemo extends StatefulWidget {
  /// Creates the demo.
  const DropdownMenuDemo({super.key});

  @override
  State<DropdownMenuDemo> createState() => _DropdownMenuDemoState();
}

const _cities = ['Lyon', 'Marseille', 'Nantes', 'Strasbourg', 'Toulouse'];

/// More cities, to filter.
const _moreCities = [
  'Angers',
  'Bordeaux',
  'Brest',
  'Dijon',
  'Grenoble',
  'Le Havre',
  'Lille',
  'Lyon',
  'Marseille',
  'Montpellier',
  'Nantes',
  'Nice',
  'Paris',
  'Reims',
  'Rennes',
  'Saint-Étienne',
  'Strasbourg',
  'Toulon',
  'Toulouse',
];

class _DropdownMenuDemoState extends State<DropdownMenuDemo> {
  final _size = TextEditingController();
  String? _city;
  String? _filteredCity;
  String? _sizeError;

  @override
  void dispose() {
    _size.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: 16);
    final sizes = [
      DropdownMenuEntry(value: 's', label: l10n.ddSizeSmall),
      DropdownMenuEntry(value: 'm', label: l10n.ddSizeMedium),
      DropdownMenuEntry(value: 'l', label: l10n.ddSizeLarge),
      DropdownMenuEntry(value: 'xl', label: l10n.ddSizeExtraLarge),
    ];
    final city = _city;
    final filteredCity = _filteredCity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.ddPickTitle,
          note: 'DropdownMenu(label:, leadingIcon:, onSelected:)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownMenu<String>(
                label: Text(l10n.ddCity),
                leadingIcon: const Icon(Icons.place_outlined),
                onSelected: (value) => setState(() => _city = value),
                dropdownMenuEntries: [
                  for (final city in _cities)
                    DropdownMenuEntry(value: city, label: city),
                ],
              ),
              gap,
              Text(city == null ? l10n.ddNone : l10n.ddPicked(city)),
            ],
          ),
        ),
        DemoSection(
          l10n.ddFilterTitle,
          note: 'DropdownMenu(enableFilter: true, hintText:, menuHeight:)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownMenu<String>(
                label: Text(l10n.ddCity),
                hintText: l10n.ddFilterHint,
                enableFilter: true,
                menuHeight: 288,
                leadingIcon: const Icon(Icons.search),
                onSelected: (value) => setState(() => _filteredCity = value),
                dropdownMenuEntries: [
                  for (final city in _moreCities)
                    DropdownMenuEntry(value: city, label: city),
                ],
              ),
              gap,
              Text(
                filteredCity == null
                    ? l10n.ddNone
                    : l10n.ddPicked(filteredCity),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.ddControllerTitle,
          note: 'controller, initialSelection, helperText, errorText',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownMenu<String>(
                controller: _size,
                initialSelection: 'm',
                label: Text(l10n.ddSize),
                helperText: l10n.ddSizeHelp,
                errorText: _sizeError,
                onSelected: (value) => setState(() => _sizeError = null),
                dropdownMenuEntries: sizes,
              ),
              gap,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => setState(_size.clear),
                    child: Text(l10n.ddClear),
                  ),
                  FilledButton(
                    onPressed: () => setState(
                      () => _sizeError = _size.text.isEmpty
                          ? l10n.ddSizeError
                          : null,
                    ),
                    child: Text(l10n.ddCheck),
                  ),
                ],
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.ddWidthsTitle,
          note: 'width, expandedInsets, enabled: false, hintText',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownMenu<String>(
                width: 240,
                label: Text(l10n.ddWidthFixed),
                dropdownMenuEntries: sizes,
              ),
              gap,
              DropdownMenu<String>(
                expandedInsets: EdgeInsets.zero,
                label: Text(l10n.ddWidthParent),
                dropdownMenuEntries: sizes,
              ),
              gap,
              DropdownMenu<String>(
                enabled: false,
                hintText: l10n.ddDisabledHint,
                dropdownMenuEntries: sizes,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
