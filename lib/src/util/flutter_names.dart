/// Categories of Flutter widgets that the rules reason about.
///
/// All names refer to classes declared by the `flutter` package unless stated
/// otherwise; callers check the declaring package as well as the name.
library;

/// Icon widgets whose only accessible content is a label parameter, mapped to
/// the name of that parameter.
const Map<String, String> iconLabelParameters = {
  'Icon': 'semanticLabel',
  'ImageIcon': 'semanticLabel',
  'AnimatedIcon': 'semanticLabel',
};

/// Image widgets, mapped to the name of their label parameter. Each also has
/// an `excludeFromSemantics` parameter.
const Map<String, String> imageLabelParameters = {
  'Image': 'semanticLabel',
  'FadeInImage': 'imageSemanticLabel',
};

/// The class name of flutter_svg's picture widget.
const String svgPictureClass = 'SvgPicture';

/// The label parameter of flutter_svg's picture widget.
const String svgLabelParameter = 'semanticsLabel';

/// Widgets whose text content is their accessible label.
const Set<String> textWidgets = {'Text', 'RichText', 'SelectableText'};

/// Single-child widgets that neither add semantics nor enlarge their child,
/// so the rules can look through them.
const Set<String> transparentSingleChild = {
  'Align',
  'AspectRatio',
  'Center',
  'ClipOval',
  'ClipPath',
  'ClipRRect',
  'ClipRect',
  'ColoredBox',
  'ConstrainedBox',
  'Container',
  'DecoratedBox',
  'DefaultTextStyle',
  'Expanded',
  'FittedBox',
  'Flexible',
  'IconTheme',
  'Ink',
  'LimitedBox',
  'Material',
  'Opacity',
  'Padding',
  'RotatedBox',
  'SafeArea',
  'SizedBox',
  'Theme',
  'Transform',
};

/// Multi-child layout widgets that don't add semantics.
const Set<String> transparentMultiChild = {
  'Column',
  'Flex',
  'ListBody',
  'Row',
  'Stack',
  'Wrap',
};

/// Widgets that are always interactive.
const Set<String> alwaysInteractive = {
  'ActionChip',
  'BackButton',
  'Checkbox',
  'CheckboxListTile',
  'ChoiceChip',
  'CloseButton',
  'CupertinoButton',
  'CupertinoCheckbox',
  'CupertinoRadio',
  'CupertinoSlider',
  'CupertinoSwitch',
  'CupertinoTextField',
  'DrawerButton',
  'DropdownButton',
  'DropdownButtonFormField',
  'DropdownMenu',
  'ElevatedButton',
  'EndDrawerButton',
  'ExpansionTile',
  'FilledButton',
  'FilterChip',
  'FloatingActionButton',
  'IconButton',
  'InputChip',
  'MaterialButton',
  'MenuItemButton',
  'OutlinedButton',
  'PopupMenuButton',
  'Radio',
  'RadioListTile',
  'RangeSlider',
  'RawMaterialButton',
  'SearchBar',
  'SegmentedButton',
  'Slider',
  'SubmenuButton',
  'Switch',
  'SwitchListTile',
  'TextButton',
  'TextField',
  'TextFormField',
  'ToggleButtons',
};

/// Selection controls: checkboxes, radio buttons and switches. They have no
/// content of their own, so their accessible label comes from a label
/// parameter, where they have one, or from their surroundings.
const Set<String> selectionControls = {
  'Checkbox',
  'CupertinoCheckbox',
  'CupertinoRadio',
  'CupertinoSwitch',
  'Radio',
  'Switch',
};

/// The [selectionControls] that take a label, mapped to its parameter.
const Map<String, String> selectionControlLabelParameters = {
  'Checkbox': 'semanticLabel',
  'CupertinoCheckbox': 'semanticLabel',
};

/// The list tile that labels a Material selection control with its title.
const Map<String, String> selectionControlListTiles = {
  'Checkbox': 'CheckboxListTile',
  'Radio': 'RadioListTile',
  'Switch': 'SwitchListTile',
};

/// List tiles that toggle their control when any part of the tile is tapped.
/// The tile is the tap target, so Flutter shrink-wraps the control by default.
const Set<String> selectionListTiles = {
  'CheckboxListTile',
  'RadioListTile',
  'SwitchListTile',
};

/// Widgets that are interactive when one of [activationHandlers] is passed.
const Set<String> gestureWidgets = {
  'CupertinoListTile',
  'GestureDetector',
  'InkResponse',
  'InkWell',
  'ListTile',
};

/// Callback parameters that make a [gestureWidgets] widget activatable.
const Set<String> activationHandlers = {
  'onDoubleTap',
  'onLongPress',
  'onLongPressEnd',
  'onLongPressStart',
  'onLongPressUp',
  'onSecondaryTap',
  'onTap',
  'onTapDown',
  'onTapUp',
};
