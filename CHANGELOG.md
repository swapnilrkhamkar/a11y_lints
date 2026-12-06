## 0.1.0

Initial release.

- On by default (warnings): `missing_button_label`, `missing_image_label`,
  `missing_gesture_label`, `missing_control_label`,
  `excluded_interactive_semantics`, `restricted_text_scaling`.
- Opt-in (infos): `hint_text_without_label`, `locked_orientation`,
  `small_tap_target`, `shrink_wrapped_tap_target`, `redundant_semantic_role`.
- Quick fixes for every rule except `locked_orientation`.
- Requires Dart 3.13 or later, and version 14.7 or later of the `analyzer`
  package.
