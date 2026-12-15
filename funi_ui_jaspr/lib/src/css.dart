import 'dart:convert';
import 'dart:math' as math;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/responsive.dart' as funi;

/// The style sheet of the funi primitives, added once by `MaterialApp`.
///
/// The layout model, to stay close to Flutter's constraints:
///
/// - every element is `border-box` (a Flutter size includes the padding and
///   the border), and every box with a child (padding, container, card,
///   ink well...) is a flex column giving its child its whole size (the
///   width by `stretch`, the height by `flex: 1`), as Flutter passes the
///   tight constraints of a box to its child: a stretched tile fills its
///   row, a list in a padding fills the scaffold body and scrolls; no
///   margin collapses;
/// - the scaffold body and an expanded child do the same;
/// - a list or a scroll view gives its children their own height (a
///   Flutter unbounded height);
/// - a center fills its parent along both axes;
/// - whether the parent sets the width of a box (Flutter's tight width)
///   is the inherited variable `--funi-tight-w`: a container's min and max
///   widths give way to it;
/// - a list tile is a flex row as wide as its parent, at least its Material
///   height (padding included), its texts in a column taking the rest.
///
/// The app fills the window, a scaffold stacks its app bar (56px, Flutter
/// `kToolbarHeight`), its body (the rest, not scrollable by itself), its
/// bottom bar; the floating action button floats 16px from the bottom end
/// of the body (Flutter elevation 6 shadow). Colors and type come from the
/// theme as inline styles.
const funiBaseCss =
    '''
html, body { margin: 0; height: 100%; }
.funi-app { position: fixed; inset: 0; display: flex; flex-direction: column;
  font-family: Roboto, system-ui, -apple-system, "Segoe UI", sans-serif;
  -webkit-font-smoothing: antialiased; -moz-osx-font-smoothing: grayscale; }
.funi-app *, .funi-app *::before, .funi-app *::after { box-sizing: border-box; }
.funi-scaffold { position: relative; flex: 1; display: flex; flex-direction: column;
  min-height: 0; }
.funi-scaffold-body { position: relative; flex: 1; min-height: 0; display: flex;
  flex-direction: column; overflow: hidden; }
.funi-scaffold-fab { position: absolute; right: 16px; bottom: 16px; }
.funi-scaffold-bottom { flex: none; }
.funi-app-bar { flex: none; display: flex; align-items: center; height: 56px;
  padding: 0 0 0 16px; }
.funi-app-bar-with-leading { padding-left: 0; }
.funi-app-bar-leading { flex: none; display: flex; align-items: center;
  justify-content: center; width: 56px; height: 100%; margin-right: 16px; }
.funi-app-bar-title { flex: 1; min-width: 0; margin: 0 16px 0 0; overflow: hidden;
  white-space: nowrap; }
.funi-app-bar-title > .funi-text { overflow: hidden; text-overflow: ellipsis; }
.funi-app-bar-title-center { text-align: center; }
.funi-app-bar-actions { flex: none; display: flex; align-items: center; }
.funi-text { display: block; margin: 0; white-space: pre-wrap;
  overflow-wrap: break-word; }
/* Flutter adds a letter spacing after each glyph, as css does, and paints
   each line half the spacing of its first glyph to the right (the box
   keeps its width): the glyphs of a text move by half the spacing of the
   text, not its box. */
.funi-glyphs { position: relative; left: calc(var(--funi-ls, 0px) / 2); }
/* The height of a line: the height of the text style (inherited, a
   factor) times the font size of the text or of its span, rounded to
   the nearest pixel as Flutter does (11px at 1.45: 16, not 15.95);
   unset when no style gives one (inherited). */
.funi-text, .funi-text * { line-height: var(--funi-line-height); }
@supports (line-height: round(1.5em, 1px)) {
  .funi-text, .funi-text * {
    line-height: round(calc(var(--funi-line-height) * 1em), 1px); }
}
.funi-icon { display: inline-flex; flex: none; align-items: center;
  justify-content: center; line-height: 1;
  color: var(--funi-icon-color, currentColor); }
.funi-vector-shape { display: inline-flex; flex: none; line-height: 0; }
.funi-vector-shape > svg { display: block; overflow: visible; }
.funi-link { cursor: pointer; outline: none; }
.funi-heading { margin: 0; font: inherit; }
a.funi-anchor { color: inherit; text-decoration: none; cursor: pointer;
  -webkit-tap-highlight-color: transparent; }
a.funi-anchor:focus-visible { outline: 2px solid currentColor;
  outline-offset: 2px; }
.funi-link:focus-visible { outline: 2px solid currentColor; outline-offset: 1px;
  border-radius: 2px; }
.funi-image { display: block; max-width: 100%; min-width: 0; min-height: 0; }
.funi-center { display: flex; align-items: center; justify-content: center;
  flex: 1 1 auto; align-self: stretch; min-width: 0; min-height: 0; }
.funi-flex { display: flex; }
.funi-row { flex-direction: row; }
.funi-row-max { width: 100%; }
.funi-column { flex-direction: column; }
/* Whether the parent sets the width of a box (Flutter's tight width
   constraints): 1 in a column stretching its children, a list, an
   expanded child of a row, a cell of a grid or a responsive row, the
   scaffold body; 0 (the box takes its own width) elsewhere: a center, an
   align, a column not stretching, a row, a wrap, a stack, a button. A
   box passing its constraints to its child (a padding, a container, a
   Material, an expanded child, a vertical scroll view) passes it on. A
   box of a fixed width sets it for its child (funi-sized-w). A
   container's constraints and a fixed width give way to it
   (boxConstraintsCss, fixedWidthCss), as in Flutter. */
:where(.funi-app *) { --funi-tight-w: 0; }
.funi-box > *, .funi-expanded > *, .funi-flexible > *,
  .funi-scroll:not(.funi-scroll-x) > * { --funi-tight-w: inherit; }
.funi-column-stretch > *, .funi-list > *, .funi-row > .funi-expanded,
  .funi-grid > *, .funi-responsive-row > *, .funi-sized-w > * {
  --funi-tight-w: 1; }
.funi-box { display: flex; flex-direction: column; }
.funi-sized { flex: none; }
.funi-column > .funi-fill-w, .funi-row > .funi-fill-h,
  .funi-center > .funi-fill-h { align-self: stretch; }
/* Never wider than the Center, as in Flutter: a wide content (a horizontal
   scroll) does not push it. */
.funi-center > .funi-fill-w { flex: 1 1 auto; min-width: 0; }
.funi-column > .funi-pass-w:is($_hasFillCss) { align-self: stretch; }
.funi-center > .funi-pass-w:is($_hasFillCss) { flex: 1 1 auto; min-width: 0; }
.funi-clip { overflow: hidden; max-width: 100%; min-width: 0; }
.funi-align { display: flex; flex-direction: column; flex: 1 1 auto;
  align-self: stretch; min-width: 0; min-height: 0; }
.funi-align::before { content: ""; flex: var(--funi-align-y) 1 0px; }
.funi-align::after { content: ""; flex: calc(1 - var(--funi-align-y)) 1 0px; }
.funi-align-row { flex: none; display: flex; flex-direction: row; min-width: 0; }
.funi-align-row::before { content: ""; flex: var(--funi-align-x) 1 0px; }
.funi-align-row::after { content: ""; flex: calc(1 - var(--funi-align-x)) 1 0px; }
.funi-align-row > * { flex: 0 1 auto; min-width: 0; }
.funi-align-row-fill::before, .funi-align-row-fill::after,
  .funi-align-row:is($_hasFillCss)::before,
  .funi-align-row:is($_hasFillCss)::after { flex: 0 0 0px; }
.funi-align-row-fill > *, .funi-align-row:is($_hasFillCss) > * {
  flex: 1 1 auto; }
.funi-stack { position: relative; display: grid;
  grid-template: minmax(0, 1fr) / minmax(0, 1fr); }
.funi-stack-clip { overflow: clip; }
.funi-stack > * { grid-area: 1 / 1; position: relative; min-width: 0;
  min-height: 0; }
.funi-stack > .funi-positioned { position: absolute; grid-area: auto; }
/* IgnorePointer: the pointer goes through the box, and through the box a
   stack puts around it to place it (an element is in the way of the
   pointer even when it paints nothing, a Flutter Positioned or Align is
   not). */
.funi-ignore, .funi-positioned:has(> .funi-ignore),
  .funi-align:has(> .funi-align-row > .funi-ignore),
  .funi-align-row:has(> .funi-ignore) { pointer-events: none; }
/* Less motion asked by the system: an implicit animation (AnimatedOpacity,
   AnimatedPositioned...) shows its new value at once, as Flutter's runs at
   a twentieth of its duration then. */
@media (prefers-reduced-motion: reduce) {
  .funi-implicit { transition-duration: 0s !important; }
}
.funi-long-press { -webkit-user-select: none; user-select: none;
  -webkit-touch-callout: none; }
/* A drag (GestureDetector.onPan*): no scroll, no text selected. */
.funi-pan { touch-action: none; -webkit-user-select: none; user-select: none;
  -webkit-touch-callout: none; }
/* A control is no text to select (Flutter selects no label of a button,
   a chip, a tile): a double click on a button selected its label, a double
   tap a word of its box. The text of the page and a link stay selectable. */
.funi-button, .funi-chip, .funi-fab, .funi-toggle, .funi-ink,
  .funi-double-tap { -webkit-user-select: none; user-select: none; }
.funi-wrap { display: flex; flex-wrap: wrap; }
.funi-grid { display: grid; align-items: stretch; }
.funi-grid-cell { min-width: 0; }
.funi-responsive-row { display: flex; flex-wrap: wrap; align-items: flex-start; }
.funi-responsive-row-cell { min-width: 0; }
.funi-layout { align-items: inherit; min-width: 0; }
.funi-layout > .funi-fill-w, .funi-layout > .funi-pass-w:is($_hasFillCss) {
  align-self: stretch; }
.funi-scroll, .funi-list { display: flex; flex-direction: column; min-height: 0;
  overflow-x: hidden; overflow-y: auto; }
.funi-scroll > *, .funi-list > * { flex: none; }
.funi-scroll-x { flex-direction: row; align-items: flex-start; overflow-x: auto;
  overflow-y: hidden; }
.funi-list-tile { flex: none; align-self: stretch; display: flex;
  flex-direction: row; align-items: center; }
.funi-list-tile-three { align-items: flex-start; }
.funi-list-tile-leading, .funi-list-tile-trailing { flex: none; display: flex;
  align-items: center; }
.funi-list-tile-trailing { justify-content: flex-end; }
.funi-list-tile-text { flex: 1 1 0px; min-width: 0; display: flex;
  flex-direction: column; }
/* A title and a subtitle where Flutter puts them (_tileTextPlacement):
   the title --funi-tile-top below the padding, the subtitle --funi-tile-gap
   below it, while they fit in the tile; at the top when they do not (the
   spacers give way before the texts). */
.funi-list-tile-placed { align-self: stretch; }
.funi-list-tile-placed::before { content: ""; flex: 1000 1 0px;
  max-height: var(--funi-tile-top); }
.funi-list-tile-placed::after { content: ""; flex: 1 1 0px; }
.funi-list-tile-gap { flex: 1000 1 0px; max-height: var(--funi-tile-gap); }
.funi-expanded, .funi-flexible { display: flex; flex-direction: column;
  min-width: 0; min-height: 0; }
.funi-box > *, .funi-expanded > *,
  .funi-scaffold-body > :not(.funi-scaffold-fab) { flex: 1 1 auto; min-height: 0; }
.funi-divider { flex: none; width: 100%; display: flex; align-items: center; }
.funi-progress { flex: none; display: block; width: 36px; height: 36px; }
.funi-sized > .funi-progress { width: auto; height: auto; }
.funi-progress > svg { display: block; }
.funi-progress-spin > svg { animation: funi-spin 1.4s linear infinite; }
@keyframes funi-spin { to { transform: rotate(360deg); } }
.funi-divider > div { flex: 1; }
.funi-ink { position: relative; z-index: 0; cursor: pointer; outline: none;
  -webkit-tap-highlight-color: transparent; }
.funi-ink::before { content: ""; position: absolute; inset: 0; z-index: -1;
  border-radius: inherit; pointer-events: none; transition: background-color 150ms; }
@media (hover: hover) { .funi-ink:hover::before { background: rgba(0, 0, 0, .04); } }
.funi-ink:focus-visible::before { background: rgba(0, 0, 0, .12); }
.funi-ink:active::before { background: rgba(188, 188, 188, .4); }
.funi-button { position: relative; z-index: 0; display: inline-flex;
  align-items: center; justify-content: center; gap: 8px; margin: 0;
  border: 0; cursor: pointer; font: inherit;
  text-align: center; outline: none; -webkit-appearance: none; appearance: none;
  -webkit-tap-highlight-color: transparent; background-color: var(--funi-bg);
  color: var(--funi-fg); box-shadow: var(--funi-shadow, none);
  --funi-icon-color: var(--funi-icon, currentColor);
  transition: box-shadow 150ms, background-color 150ms, color 150ms; }
.funi-button::before { content: ""; position: absolute; inset: 0; z-index: -1;
  border-radius: inherit; pointer-events: none; transition: background-color 150ms; }
/* The side (an outlined button): over the edge, inside the box, as Flutter
   paints it; a border would take room. */
.funi-button::after { content: ""; position: absolute; inset: 0;
  border: var(--funi-side-width, 0px) solid var(--funi-side, transparent);
  border-radius: inherit; pointer-events: none; transition: border-color 150ms; }
.funi-button-icon > .funi-text { flex: 0 1 auto; min-width: 0; }
.funi-button:focus-visible { background-color: var(--funi-bg-focus, var(--funi-bg));
  color: var(--funi-fg-focus, var(--funi-fg));
  box-shadow: var(--funi-shadow-focus, var(--funi-shadow, none));
  --funi-icon-color: var(--funi-icon-focus, var(--funi-icon, currentColor)); }
.funi-button:focus-visible::before { background-color: var(--funi-overlay-focus, transparent); }
.funi-button:focus-visible::after {
  border-color: var(--funi-side-focus, var(--funi-side, transparent)); }
@media (hover: hover) {
  .funi-button:hover { background-color: var(--funi-bg-hover, var(--funi-bg));
    color: var(--funi-fg-hover, var(--funi-fg));
    box-shadow: var(--funi-shadow-hover, var(--funi-shadow, none));
    --funi-icon-color: var(--funi-icon-hover, var(--funi-icon, currentColor)); }
  .funi-button:hover::before { background-color: var(--funi-overlay-hover, transparent); }
  .funi-button:hover::after {
    border-color: var(--funi-side-hover, var(--funi-side, transparent)); }
}
.funi-button:active { background-color: var(--funi-bg-press, var(--funi-bg));
  color: var(--funi-fg-press, var(--funi-fg));
  box-shadow: var(--funi-shadow-press, var(--funi-shadow, none));
  --funi-icon-color: var(--funi-icon-press, var(--funi-icon, currentColor)); }
.funi-button:active::before { background-color: var(--funi-overlay-press, transparent); }
.funi-button:active::after {
  border-color: var(--funi-side-press, var(--funi-side, transparent)); }
.funi-button:disabled { cursor: default; }
.funi-field { position: relative; box-sizing: border-box; width: 100%;
  min-width: 0; display: flex; flex-direction: column;
  --funi-bw-now: var(--funi-field-bw); --funi-bc-now: var(--funi-field-bc);
  --funi-flabel-now: var(--funi-flabel-color); }
.funi-field:not(.funi-field-disabled):hover {
  --funi-bw-now: var(--funi-field-bw-hover, var(--funi-field-bw));
  --funi-bc-now: var(--funi-field-bc-hover, var(--funi-field-bc));
  --funi-flabel-now: var(--funi-flabel-color-hover, var(--funi-flabel-color)); }
/* After the hover, as specific: a focused field keeps its focus colors
   under the mouse (Flutter resolves focused first). */
.funi-field:not(.funi-field-disabled):focus-within {
  --funi-bw-now: var(--funi-field-bw-focus, var(--funi-field-bw));
  --funi-bc-now: var(--funi-field-bc-focus, var(--funi-field-bc));
  --funi-flabel-now: var(--funi-flabel-color-focus, var(--funi-flabel-color)); }
.funi-field-box { position: relative; box-sizing: border-box; display: block;
  background-color: var(--funi-field-fill, transparent); cursor: text;
  transition: background-color 150ms; }
/* Flutter: no hover fill on a focused field. */
.funi-field-filled:not(.funi-field-disabled, :focus-within):hover
  > .funi-field-box {
  background-color: var(--funi-field-fill-hover, var(--funi-field-fill)); }
.funi-field-disabled > .funi-field-box { cursor: default; }
.funi-field-underline > .funi-field-box::after { content: ""; position: absolute;
  left: 0; right: 0; bottom: 0; pointer-events: none;
  border-bottom: var(--funi-bw-now) solid var(--funi-bc-now);
  transition: border-color 150ms; }
.funi-field-notch { position: absolute; left: 0; right: 0; bottom: 0;
  top: calc(var(--funi-bw-now) / 2 - 6px); margin: 0; padding: 0;
  border: var(--funi-bw-now) solid var(--funi-bc-now); pointer-events: none;
  min-width: 0; overflow: hidden; text-align: left;
  transition: border-color 150ms; }
.funi-field-notch > legend { float: unset; width: auto; overflow: hidden;
  display: block; padding: 0; height: 12px; line-height: 12px;
  visibility: hidden; max-width: 0.01px; white-space: nowrap;
  transition: max-width 50ms; }
.funi-field-notch > legend > span { display: inline-block; line-height: 12px; }
.funi-field-float .funi-field-notch > legend,
.funi-field-auto:focus-within .funi-field-notch > legend { max-width: 100%;
  transition: max-width 100ms 50ms; }
.funi-field-label { position: absolute; top: 50%; transform-origin: left top;
  transform: translateY(-50%) scale(1); line-height: 1; white-space: nowrap;
  overflow: hidden; text-overflow: ellipsis; pointer-events: none;
  color: var(--funi-label-color);
  transition: top 167ms cubic-bezier(0.4, 0, 0.2, 1),
    left 167ms cubic-bezier(0.4, 0, 0.2, 1),
    transform 167ms cubic-bezier(0.4, 0, 0.2, 1), color 167ms; }
.funi-field-float .funi-field-label,
.funi-field-auto:focus-within .funi-field-label {
  top: var(--funi-flabel-top); left: var(--funi-flabel-left) !important;
  transform: translateY(0) scale(0.75); color: var(--funi-flabel-now);
  font-size: var(--funi-flabel-fs) !important;
  font-weight: var(--funi-flabel-fw) !important;
  letter-spacing: var(--funi-flabel-ls) !important;
  font-family: var(--funi-flabel-ff) !important;
  max-width: none !important; }
.funi-field-label-hidden .funi-field-label { opacity: 0; }
.funi-field-input { display: block; box-sizing: content-box; width: 100%;
  min-width: 0; margin: 0; padding: 0; border: 0; outline: none;
  background: transparent; color: inherit; font: inherit;
  caret-color: var(--funi-caret); resize: none; -webkit-appearance: none;
  appearance: none; }
.funi-field-input::placeholder { color: var(--funi-hint-color); opacity: 1;
  transition: color 150ms; }
.funi-field-labeled:not(.funi-field-float, .funi-field-auto:focus-within)
  .funi-field-input::placeholder { color: transparent; }
.funi-field-icon { position: absolute; top: 50%; transform: translateY(-50%);
  width: 48px; height: 48px; display: flex; align-items: center;
  justify-content: center; }
.funi-field-prefix { left: 0; }
.funi-field-suffix { right: 0; }
.funi-field-support { display: flex; gap: 16px; }
/* Flutter: one line, an ellipsis (no helperMaxLines, errorMaxLines). */
.funi-field-helper { flex: 1 1 auto; min-width: 0; overflow: hidden;
  text-overflow: ellipsis; white-space: nowrap; }
.funi-field-counter { flex: none; text-align: end; }
dialog.funi-modal { box-sizing: border-box; flex-direction: column;
  max-width: calc(100vw - 32px); max-height: calc(100dvh - 48px);
  margin: auto; padding: 0; border: 0; border-radius: 28px; overflow: auto;
  font: inherit; outline: none; }
dialog.funi-modal[open] { display: flex; }
dialog.funi-modal::backdrop { background: rgba(0, 0, 0, .54); }
.funi-field-trailing { position: absolute; top: 0; bottom: 0; display: flex;
  align-items: center; justify-content: center; pointer-events: none; }
.funi-dropdown > .funi-field-box { cursor: pointer; }
.funi-dropdown.funi-field-disabled > .funi-field-box { cursor: default; }
.funi-dropdown-value { display: flex; align-items: center; min-width: 0;
  overflow: hidden; white-space: nowrap; }
.funi-dropdown-value > * { flex: 0 1 auto; min-width: 0; }
.funi-dropdown-value .funi-text { overflow: hidden; text-overflow: ellipsis;
  white-space: nowrap; }
.funi-dropdown-icon { display: flex; }
/* A DropdownMenu: as wide as its widest entry (its hidden rows), at the
   start of its parent; or of its width, or of the parent's. */
.funi-dropdown-menu { display: flex; flex-direction: column;
  align-items: flex-start; box-sizing: border-box; min-width: 0;
  max-width: 100%; }
.funi-dropdown-menu > .funi-field { width: max-content; min-width: 112px;
  max-width: 100%; }
.funi-dropdown-menu-sized { align-items: stretch; }
.funi-dropdown-menu-expanded { align-self: stretch; }
.funi-dropdown-menu-sized > .funi-field { width: 100%; min-width: 0; }
.funi-dropdown-menu-fit > .funi-field > :is(.funi-field-box, .funi-field-support) {
  contain: inline-size; }
.funi-dropdown-menu-sizer { height: 0; overflow: hidden; visibility: hidden; }
.funi-dropdown-menu-sizer > div { width: max-content; white-space: nowrap; }
.funi-dropdown-menu-entry { display: inline-block; box-sizing: border-box;
  min-width: 64px; }
.funi-dropdown-text { min-width: 0; overflow: hidden; text-overflow: ellipsis;
  white-space: nowrap; }
.funi-field-hint { color: var(--funi-hint-color); transition: color 150ms; }
.funi-field-labeled:not(.funi-field-float, .funi-field-auto:focus-within)
  .funi-field-hint { color: transparent; }
/* The list of the browser, over the field: invisible, it takes the taps,
   the focus and the keys. 16px: no zoom on a phone. */
.funi-dropdown-select { position: absolute; inset: 0; width: 100%; height: 100%;
  margin: 0; padding: 0; border: 0; opacity: 0; cursor: pointer;
  font-size: 16px; -webkit-appearance: none; appearance: none; }
.funi-dropdown-select:disabled { cursor: default; }
/* An icon of the decoration: a tap goes through to the list, a button of
   it takes its own. */
.funi-dropdown .funi-field-icon { z-index: 1; pointer-events: none; }
.funi-dropdown .funi-field-icon :is(button, a, [role=button]) {
  pointer-events: auto; }
/* An editable DropdownMenu (a desktop): its text typed, its arrow a
   button (Flutter's cursors). */
.funi-dropdown-editable > .funi-field-box { cursor: text; }
.funi-dropdown-editable:not(.funi-field-disabled) .funi-field-suffix {
  pointer-events: auto; cursor: pointer; }
.funi-dropdown-input { text-overflow: ellipsis; }
/* The open menu of a dropdown (a popover, in the top layer): Material's
   menu, placed by the script (left, top, width, max-height inline). */
.funi-menu { position: fixed; inset: auto; margin: 0; padding: 8px 0;
  box-sizing: border-box; border: 0; overflow-x: hidden; overflow-y: auto;
  overscroll-behavior: contain; outline: none; cursor: default;
  -webkit-user-select: none; user-select: none; }
.funi-menu-placed { animation: funi-menu-in 120ms cubic-bezier(0.2, 0, 0, 1); }
@keyframes funi-menu-in { from { opacity: 0; } }
.funi-menu-item { position: relative; z-index: 0; display: flex;
  align-items: center; gap: 12px; box-sizing: border-box; min-height: 48px;
  padding: 0 var(--funi-menu-item-padding, 12px); white-space: nowrap;
  cursor: pointer; }
.funi-menu-item::before { content: ""; position: absolute; inset: 0;
  z-index: -1; pointer-events: none; }
.funi-menu-item-highlighted::before {
  background-color: var(--funi-menu-highlight); }
/* Hovered: its overlay over the highlight, if any. */
.funi-menu-item:not([aria-disabled]):hover::before {
  background-image: linear-gradient(var(--funi-menu-hover),
    var(--funi-menu-hover)); }
.funi-menu-item[aria-disabled] { cursor: default;
  color: var(--funi-menu-disabled); --funi-icon-color: var(--funi-menu-disabled); }
.funi-menu-label { flex: 1 1 auto; min-width: 0; overflow: hidden;
  text-overflow: ellipsis; }
.funi-menu-icon { flex: none; display: flex; }
.funi-toggle { position: relative; z-index: 0; display: inline-flex; flex: none;
  align-items: center; justify-content: center; margin: 0; padding: 0;
  border: 0; background: none; cursor: pointer; outline: none;
  -webkit-appearance: none; appearance: none;
  -webkit-tap-highlight-color: transparent; }
.funi-toggle:disabled { cursor: default; }
.funi-checkbox { width: 48px; height: 48px; }
.funi-checkbox::before { content: ""; position: absolute; left: 4px; top: 4px;
  width: 40px; height: 40px; border-radius: 50%; z-index: -1;
  transition: background-color 150ms; }
.funi-checkbox-box { box-sizing: border-box; width: 18px; height: 18px;
  display: flex; align-items: center; justify-content: center;
  border-radius: var(--funi-cb-radius);
  border: var(--funi-cb-bw) solid var(--funi-cb-side);
  background-color: var(--funi-cb-fill);
  transition: background-color 150ms, border-color 150ms; }
.funi-checkbox-box > svg { flex: none; margin: calc(-1 * var(--funi-cb-bw)); }
.funi-checkbox:focus-visible::before {
  background-color: var(--funi-overlay-focus, transparent); }
.funi-checkbox:focus-visible > .funi-checkbox-box {
  background-color: var(--funi-cb-fill-focus, var(--funi-cb-fill));
  border-color: var(--funi-cb-side-focus, var(--funi-cb-side));
  border-width: var(--funi-cb-bw-focus, var(--funi-cb-bw)); }
@media (hover: hover) {
  .funi-checkbox:hover::before {
    background-color: var(--funi-overlay-hover, transparent); }
  .funi-checkbox:hover > .funi-checkbox-box {
    background-color: var(--funi-cb-fill-hover, var(--funi-cb-fill));
    border-color: var(--funi-cb-side-hover, var(--funi-cb-side));
    border-width: var(--funi-cb-bw-hover, var(--funi-cb-bw)); }
}
.funi-checkbox:active::before {
  background-color: var(--funi-overlay-press, transparent); }
.funi-checkbox:active > .funi-checkbox-box {
  background-color: var(--funi-cb-fill-press, var(--funi-cb-fill));
  border-color: var(--funi-cb-side-press, var(--funi-cb-side));
  border-width: var(--funi-cb-bw-press, var(--funi-cb-bw)); }
.funi-switch { width: 60px; height: 48px; --funi-sw-x: 20px; --funi-sw-y: 24px;
  --funi-sw-d: 16px; }
.funi-switch-on { --funi-sw-x: 40px; --funi-sw-d: 24px; }
.funi-switch:active:not(:disabled) { --funi-sw-d: 28px; }
.funi-switch-track { position: absolute; left: 4px;
  top: calc(var(--funi-sw-y) - 16px); width: 52px;
  height: 32px; box-sizing: border-box; border-radius: 16px;
  border: 2px solid var(--funi-sw-outline);
  background-color: var(--funi-sw-track);
  transition: background-color 150ms, border-color 150ms; }
.funi-switch-overlay { position: absolute; top: calc(var(--funi-sw-y) - 20px);
  width: 40px; height: 40px;
  left: calc(var(--funi-sw-x) - 20px); border-radius: 50%;
  transition: left 300ms cubic-bezier(0.4, 0, 0.2, 1), background-color 150ms; }
.funi-switch-thumb { position: absolute; border-radius: 50%;
  left: calc(var(--funi-sw-x) - var(--funi-sw-d) / 2);
  top: calc(var(--funi-sw-y) - var(--funi-sw-d) / 2);
  width: var(--funi-sw-d); height: var(--funi-sw-d);
  background-color: var(--funi-sw-thumb);
  transition: left 300ms cubic-bezier(0.4, 0, 0.2, 1),
    top 150ms, width 150ms, height 150ms, background-color 150ms; }
.funi-switch:focus-visible > .funi-switch-overlay {
  background-color: var(--funi-overlay-focus, transparent); }
.funi-switch:focus-visible > .funi-switch-thumb {
  background-color: var(--funi-sw-thumb-focus, var(--funi-sw-thumb)); }
.funi-switch:focus-visible > .funi-switch-track {
  background-color: var(--funi-sw-track-focus, var(--funi-sw-track)); }
@media (hover: hover) {
  .funi-switch:hover > .funi-switch-overlay {
    background-color: var(--funi-overlay-hover, transparent); }
  .funi-switch:hover > .funi-switch-thumb {
    background-color: var(--funi-sw-thumb-hover, var(--funi-sw-thumb)); }
  .funi-switch:hover > .funi-switch-track {
    background-color: var(--funi-sw-track-hover, var(--funi-sw-track)); }
}
.funi-switch:active > .funi-switch-overlay {
  background-color: var(--funi-overlay-press, transparent); }
.funi-switch:active > .funi-switch-thumb {
  background-color: var(--funi-sw-thumb-press, var(--funi-sw-thumb)); }
.funi-switch:active > .funi-switch-track {
  background-color: var(--funi-sw-track-press, var(--funi-sw-track)); }
.funi-radio { width: 48px; height: 48px;
  --funi-radio-now: var(--funi-radio-fill); }
.funi-radio::before { content: ""; position: absolute; left: 4px; top: 4px;
  width: 40px; height: 40px; border-radius: 50%; z-index: -1;
  transition: background-color 150ms; }
.funi-radio-ring { box-sizing: border-box; width: 18px; height: 18px;
  display: flex; align-items: center; justify-content: center;
  border-radius: 50%; border: 2px solid var(--funi-radio-now);
  transition: border-color 150ms; }
.funi-radio-dot { width: 9px; height: 9px; border-radius: 50%;
  background-color: var(--funi-radio-now); transform: scale(0);
  transition: transform 150ms, background-color 150ms; }
.funi-radio-on .funi-radio-dot { transform: scale(1); }
.funi-radio:focus-visible {
  --funi-radio-now: var(--funi-radio-fill-focus, var(--funi-radio-fill)); }
.funi-radio:focus-visible::before {
  background-color: var(--funi-overlay-focus, transparent); }
@media (hover: hover) {
  .funi-radio:hover {
    --funi-radio-now: var(--funi-radio-fill-hover, var(--funi-radio-fill)); }
  .funi-radio:hover::before {
    background-color: var(--funi-overlay-hover, transparent); }
}
.funi-radio:active {
  --funi-radio-now: var(--funi-radio-fill-press, var(--funi-radio-fill)); }
.funi-radio:active::before {
  background-color: var(--funi-overlay-press, transparent); }
/* The control of a list tile: the tile is the control, this is its look,
   shrunk as Flutter's (no tap target of its own). */
.funi-toggle-tile { pointer-events: none; cursor: inherit; }
.funi-toggle-tile.funi-checkbox, .funi-toggle-tile.funi-radio { width: 40px;
  height: 40px; }
.funi-toggle-tile.funi-checkbox::before, .funi-toggle-tile.funi-radio::before {
  left: 0; top: 0; }
.funi-toggle-tile.funi-switch { height: 40px; --funi-sw-y: 20px; }
.funi-chip { position: relative; z-index: 0; display: inline-flex; flex: none;
  align-items: center; justify-content: center; max-width: 100%;
  min-width: 48px; min-height: 48px; margin: 0; padding: 0;
  border: 0; background: none; cursor: pointer; outline: none; font: inherit;
  color: inherit; text-align: start; -webkit-appearance: none; appearance: none;
  -webkit-tap-highlight-color: transparent; }
.funi-chip:disabled { cursor: default; }
.funi-chip-box { position: relative; z-index: 0; display: flex;
  align-items: center; min-width: 0; padding: 8px; overflow: hidden;
  transition: background-color 150ms, border-color 150ms; }
.funi-chip-box::before { content: ""; position: absolute; inset: 0; z-index: -1;
  pointer-events: none; transition: background-color 150ms; }
@media (hover: hover) {
  .funi-chip:not(:disabled):hover > .funi-chip-box::before {
    background: rgba(0, 0, 0, .04); }
}
.funi-chip:focus-visible > .funi-chip-box::before { background: rgba(0, 0, 0, .12); }
.funi-chip:not(:disabled):active > .funi-chip-box::before {
  background: rgba(188, 188, 188, .4); }
.funi-chip-check { flex: none; display: flex; width: 20px; height: 20px; }
.funi-chip-label { min-width: 0; padding: 0 8px; }
.funi-chip:disabled .funi-chip-check, .funi-chip:disabled .funi-chip-label {
  opacity: .38; }
.funi-fab { position: relative; display: inline-flex; align-items: center;
  justify-content: center; width: 56px; height: 56px; padding: 0; border: none;
  border-radius: 16px; cursor: pointer; overflow: hidden; font: inherit;
  box-shadow: 0 3px 5px -1px rgba(0, 0, 0, .2), 0 6px 10px 0 rgba(0, 0, 0, .14),
    0 1px 18px 0 rgba(0, 0, 0, .12);
  transition: box-shadow 150ms; -webkit-tap-highlight-color: transparent; }
.funi-fab > * { position: relative; }
.funi-fab::before { content: ""; position: absolute; inset: 0;
  background: currentColor; opacity: 0; transition: opacity 150ms; }
.funi-fab:hover { box-shadow: 0 5px 5px -3px rgba(0, 0, 0, .2),
  0 8px 10px 1px rgba(0, 0, 0, .14), 0 3px 14px 2px rgba(0, 0, 0, .12); }
.funi-fab:hover::before { opacity: .08; }
.funi-fab:focus-visible { outline: 2px solid currentColor; outline-offset: 2px; }
.funi-fab:focus-visible::before, .funi-fab:active::before { opacity: .1; }
.funi-fab:disabled { cursor: default; box-shadow: none; opacity: .38; }
''';

/// A box around a widget built later (`funi-pass-w`: a container without a
/// width, a padding), as a parent in a selector.
const _passCss = '.funi-pass-w > ';

/// The `:has()` selectors of an element holding one that fills the width
/// (`funi-fill-w`), as its child or below up to four `funi-pass-w` boxes:
/// css has no "any number of", and `:has()` does not nest.
const _hasFillCss =
    ':has(> .funi-fill-w), '
    ':has(> $_passCss.funi-fill-w), '
    ':has(> $_passCss$_passCss.funi-fill-w), '
    ':has(> $_passCss$_passCss$_passCss.funi-fill-w), '
    ':has(> $_passCss$_passCss$_passCss$_passCss.funi-fill-w)';

/// A css color: `#rrggbb`, or `rgba()` when not opaque.
String colorCss(funi.Color color) {
  if (color.alpha == 0xff) {
    return '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
  }
  final alpha = (color.alpha / 255).toStringAsFixed(3);
  return 'rgba(${color.red}, ${color.green}, ${color.blue}, $alpha)';
}

/// A css length in pixels.
String pxCss(num value) =>
    value == value.roundToDouble() ? '${value.round()}px' : '${value}px';

/// A css number: an integer as one, four decimals at most otherwise.
String numberCss(num value) {
  if (value == value.roundToDouble()) {
    return '${value.round()}';
  }
  final text = value.toStringAsFixed(4);
  return text.replaceFirst(RegExp(r'0+$'), '');
}

/// The css easing of a curve: `linear`, or the `cubic-bezier` of its
/// control points (the ones Flutter runs).
String curveCss(funi.Curve curve) => switch (curve) {
  funi.Cubic(a: 0, b: 0, c: 1, d: 1) => 'linear',
  funi.Cubic(:final a, :final b, :final c, :final d) =>
    'cubic-bezier(${numberCss(a)}, ${numberCss(b)}, ${numberCss(c)}, '
        '${numberCss(d)})',
};

/// The css `transition` of [properties], each over [duration] and eased by
/// [curve].
String transitionCss(
  List<String> properties,
  Duration duration,
  funi.Curve curve,
) {
  final timing = '${duration.inMilliseconds}ms ${curveCss(curve)}';
  return [for (final property in properties) '$property $timing'].join(', ');
}

/// The css `transform-origin` of an alignment: the point of the box a
/// scale keeps in place, in percents of its size.
String transformOriginCss(funi.Alignment alignment) =>
    '${numberCss((alignment.x + 1) * 50)}% '
    '${numberCss((alignment.y + 1) * 50)}%';

/// The css declarations of a text style (its non null fields only, the
/// others are inherited).
///
/// Its height is the `--funi-line-height` variable, inherited: the
/// `.funi-text` rule makes the line height of a text from it and the
/// font size of the text, in whole pixels as Flutter. Unless
/// [lineHeight] is false (a text, a span: the rule gives it), its
/// `line-height` too, for the elements of a box that are no text.
Map<String, String> textStyleCss(
  funi.TextStyle? style, {
  bool lineHeight = true,
}) {
  if (style == null) {
    return const {};
  }
  final color = style.color;
  final backgroundColor = style.backgroundColor;
  final fontSize = style.fontSize;
  final fontWeight = style.fontWeight;
  final fontStyle = style.fontStyle;
  final fontFamily = style.fontFamily;
  final letterSpacing = style.letterSpacing;
  final height = style.height;
  final decoration = style.decoration;
  final decorationColor = style.decorationColor;
  return {
    if (color != null) 'color': colorCss(color),
    if (backgroundColor != null) 'background-color': colorCss(backgroundColor),
    if (fontSize != null) 'font-size': pxCss(fontSize),
    if (fontWeight != null) 'font-weight': '${fontWeight.value}',
    if (fontStyle != null) 'font-style': fontStyle.name,
    if (fontFamily != null) 'font-family': fontFamilyCss(fontFamily),
    if (letterSpacing != null) ...{
      'letter-spacing': pxCss(letterSpacing),
      // Read by the glyphs of a text (funi-glyphs).
      '--funi-ls': pxCss(letterSpacing),
    },
    if (height != null) ...{
      '--funi-line-height': '$height',
      if (lineHeight) 'line-height': '$height',
    },
    if (decoration != null)
      'text-decoration-line': textDecorationCss(decoration),
    if (decorationColor != null)
      'text-decoration-color': colorCss(decorationColor),
  };
}

/// The css `font-family` of a family: the family, then the fonts of the
/// page while it loads or for the glyphs it lacks (as Flutter falls back on
/// the platform's).
String fontFamilyCss(String family) {
  final fallback = family.toLowerCase().contains('mono')
      ? 'ui-monospace, Menlo, Consolas, monospace'
      : 'Roboto, system-ui, -apple-system, "Segoe UI", sans-serif';
  return '"$family", $fallback';
}

/// The `@font-face` rules of [fonts]: the browser downloads a file the
/// first time a text needs it, the fallback font shown meanwhile. The url
/// is the asset key, relative to the page (its base). A font with web files
/// gets a rule per file (its `unicode-range`) in place of its own file, in
/// the reverse order of the list: for a character in several ranges the
/// browser tries the last rule first, the first of the list.
String fontFaceCss(Iterable<funi.FontAsset> fonts) => [
  for (final font in fonts)
    if (font.web.isEmpty)
      _fontFaceRule(font, font.asset, null)
    else
      for (final web in font.web.reversed)
        _fontFaceRule(font, web.asset, web.unicodeRange),
].join('\n');

String _fontFaceRule(funi.FontAsset font, String asset, String? range) {
  final format = _fontFormats[asset.split('.').last.toLowerCase()];
  return '@font-face { font-family: "${font.family}"; '
      'src: url("$asset")${format == null ? '' : ' format("$format")'}; '
      'font-weight: ${font.weight.value}; font-style: ${font.style.name}; '
      '${range == null ? '' : 'unicode-range: $range; '}'
      'font-display: swap; }';
}

/// The css `format()` of a font file extension.
const _fontFormats = {
  'woff2': 'woff2',
  'woff': 'woff',
  'ttf': 'truetype',
  'otf': 'opentype',
};

/// The css `text-decoration-line` of a text decoration.
String textDecorationCss(funi.TextDecoration decoration) {
  final lines = [
    if (decoration.contains(funi.TextDecoration.underline)) 'underline',
    if (decoration.contains(funi.TextDecoration.overline)) 'overline',
    if (decoration.contains(funi.TextDecoration.lineThrough)) 'line-through',
  ];
  return lines.isEmpty ? 'none' : lines.join(' ');
}

/// The css declarations of the alignment and the line limit of a text.
Map<String, String> textLayoutCss(
  funi.TextAlign? textAlign,
  int? maxLines,
  funi.TextOverflow? overflow,
) => {
  if (textAlign != null)
    'text-align': switch (textAlign) {
      funi.TextAlign.left => 'left',
      funi.TextAlign.right => 'right',
      funi.TextAlign.center => 'center',
      funi.TextAlign.justify => 'justify',
      funi.TextAlign.start => 'start',
      funi.TextAlign.end => 'end',
    },
  if (maxLines == 1) ...{
    'white-space': 'pre',
    // At most the width of its parent (Flutter's max width): one line does
    // not wrap, its min width is the whole line.
    'max-width': '100%',
    'overflow': 'hidden',
    if (overflow == funi.TextOverflow.ellipsis) 'text-overflow': 'ellipsis',
  } else if (maxLines != null) ...{
    'display': '-webkit-box',
    '-webkit-box-orient': 'vertical',
    '-webkit-line-clamp': '$maxLines',
    'overflow': 'hidden',
  },
};

/// The `justify-content` of a row or a column.
String mainAxisAlignmentCss(funi.MainAxisAlignment value) => switch (value) {
  funi.MainAxisAlignment.start => 'flex-start',
  funi.MainAxisAlignment.end => 'flex-end',
  funi.MainAxisAlignment.center => 'center',
  funi.MainAxisAlignment.spaceBetween => 'space-between',
  funi.MainAxisAlignment.spaceAround => 'space-around',
  funi.MainAxisAlignment.spaceEvenly => 'space-evenly',
};

/// The `align-items` of a row or a column.
String crossAxisAlignmentCss(funi.CrossAxisAlignment value) => switch (value) {
  funi.CrossAxisAlignment.start => 'flex-start',
  funi.CrossAxisAlignment.end => 'flex-end',
  funi.CrossAxisAlignment.center => 'center',
  funi.CrossAxisAlignment.stretch => 'stretch',
};

/// The `justify-content` of a wrap.
String wrapAlignmentCss(funi.WrapAlignment value) => switch (value) {
  funi.WrapAlignment.start => 'flex-start',
  funi.WrapAlignment.end => 'flex-end',
  funi.WrapAlignment.center => 'center',
  funi.WrapAlignment.spaceBetween => 'space-between',
  funi.WrapAlignment.spaceAround => 'space-around',
  funi.WrapAlignment.spaceEvenly => 'space-evenly',
};

/// The `align-items` of a wrap.
String wrapCrossAlignmentCss(funi.WrapCrossAlignment value) => switch (value) {
  funi.WrapCrossAlignment.start => 'flex-start',
  funi.WrapCrossAlignment.end => 'flex-end',
  funi.WrapCrossAlignment.center => 'center',
};

/// A css `padding` or `margin` value.
String edgeInsetsCss(funi.EdgeInsets value) =>
    '${pxCss(value.top)} ${pxCss(value.right)} ${pxCss(value.bottom)} '
    '${pxCss(value.left)}';

/// A css `border-radius` value.
String borderRadiusCss(funi.BorderRadius value) {
  final corners = [
    value.topLeft,
    value.topRight,
    value.bottomRight,
    value.bottomLeft,
  ];
  if (corners.every((corner) => corner == value.topLeft)) {
    return pxCss(value.topLeft.x);
  }
  return corners.map((corner) => pxCss(corner.x)).join(' ');
}

String _borderSideCss(funi.BorderSide side) => side.width == 0
    ? 'none'
    : '${pxCss(side.width)} solid ${colorCss(side.color)}';

/// The css `border` declarations of a border.
Map<String, String> borderCss(funi.Border border) => border.isUniform
    ? {'border': _borderSideCss(border.top)}
    : {
        'border-top': _borderSideCss(border.top),
        'border-right': _borderSideCss(border.right),
        'border-bottom': _borderSideCss(border.bottom),
        'border-left': _borderSideCss(border.left),
      };

/// The css corners and border of a shape: a stadium has round ends.
Map<String, String> shapeCss(funi.ShapeBorder shape) {
  final side = shape.side;
  return {
    'border-radius': switch (shape) {
      funi.RoundedRectangleBorder(:final borderRadius) => borderRadiusCss(
        borderRadius,
      ),
      funi.StadiumBorder() => '9999px',
    },
    if (side.width > 0) ...borderCss(funi.Border.fromBorderSide(side)),
  };
}

/// The css blur of a Flutter blur radius: Flutter blurs with a sigma of
/// `radius * 0.57735 + 0.5`, css with a sigma of half its blur.
double blurCss(double blurRadius) =>
    blurRadius <= 0 ? 0 : 2 * (blurRadius * 0.57735 + 0.5);

/// A css `box-shadow` value.
String boxShadowCss(List<funi.BoxShadow> shadows) => shadows.isEmpty
    ? 'none'
    : shadows
          .map(
            (shadow) =>
                '${pxCss(shadow.offset.dx)} ${pxCss(shadow.offset.dy)} '
                '${_number(blurCss(shadow.blurRadius))}px '
                '${pxCss(shadow.spreadRadius)} ${colorCss(shadow.color)}',
          )
          .join(', ');

/// A css gradient: the angle from begin to end (exact in a square box).
String gradientCss(funi.Gradient gradient) => switch (gradient) {
  funi.LinearGradient() => _linearGradientCss(gradient),
};

String _linearGradientCss(funi.LinearGradient gradient) {
  final dx = gradient.end.x - gradient.begin.x;
  final dy = gradient.end.y - gradient.begin.y;
  final degrees = (math.atan2(dx, -dy) * 180 / math.pi) % 360;
  final colors = gradient.colors;
  final stops = gradient.stops;
  String stop(int i) {
    final color = colorCss(colors[i]);
    if (stops == null || i >= stops.length) {
      return color;
    }
    return '$color ${_number(stops[i] * 100)}%';
  }

  final parts = [for (var i = 0; i < colors.length; i++) stop(i)];
  return 'linear-gradient(${_number(degrees)}deg, ${parts.join(', ')})';
}

String _number(double value) => value == value.roundToDouble()
    ? '${value.round()}'
    : value.toStringAsFixed(2);

/// The css declarations of a box decoration.
Map<String, String> boxDecorationCss(funi.BoxDecoration decoration) {
  final color = decoration.color;
  final border = decoration.border;
  final borderRadius = decoration.borderRadius;
  final shadows = decoration.boxShadow;
  final gradient = decoration.gradient;
  return {
    if (color != null) 'background-color': colorCss(color),
    if (gradient != null) 'background-image': gradientCss(gradient),
    if (border != null) ...borderCss(border),
    if (borderRadius != null) 'border-radius': borderRadiusCss(borderRadius),
    if (shadows != null) 'box-shadow': boxShadowCss(shadows),
  };
}

/// The css declarations of box constraints (the infinite ones omitted).
///
/// The widths give way to one the parent sets (`--funi-tight-w` 1,
/// Flutter's tight constraints, which win over the box's): no minimum
/// then, and a maximum far beyond any page (css has no `none` to pick
/// there; a percentage would be ignored where the parent takes the width
/// of its content).
///
/// Without [widths], the heights only: the widths of a box of a fixed width
/// are [fixedWidthCss]'s.
Map<String, String> boxConstraintsCss(
  funi.BoxConstraints constraints, {
  bool widths = true,
}) => {
  if (widths && constraints.minWidth > 0 && constraints.minWidth.isFinite)
    'min-width':
        'calc(${pxCss(constraints.minWidth)} * (1 - var(--funi-tight-w, 0)))',
  if (widths && constraints.maxWidth.isFinite)
    'max-width':
        'calc(${pxCss(constraints.maxWidth)} + '
        'var(--funi-tight-w, 0) * 100000px)',
  if (constraints.minHeight > 0 && constraints.minHeight.isFinite)
    'min-height': pxCss(constraints.minHeight),
  if (constraints.maxHeight.isFinite)
    'max-height': pxCss(constraints.maxHeight),
};

/// The css widths of a box of a fixed [width] (`width`, `min-width`,
/// `max-width`), within its [constraints] when it has some (Flutter's
/// `BoxConstraints.tighten`): the width a parent sets wins over it
/// (`--funi-tight-w` 1, Flutter's tight constraints), its min and max
/// widths 100% then. The width itself stays in pixels: a percentage in it
/// would count as `auto` in a parent sized by its content (a stack, a
/// row); in a min or max width it counts as none there.
Map<String, String> fixedWidthCss(
  double width, [
  funi.BoxConstraints? constraints,
]) => {
  'width': pxCss(
    constraints == null
        ? width
        : width.clamp(constraints.minWidth, constraints.maxWidth),
  ),
  'min-width': 'calc(100% * var(--funi-tight-w, 0))',
  'max-width':
      'calc(100% * var(--funi-tight-w, 0) + '
      '100000px * (1 - var(--funi-tight-w, 0)))',
};

/// The css `box-shadow` of a Material elevation (the Material 3 levels:
/// 1, 3, 6, 8 and 12).
String elevationCss(double elevation) {
  if (elevation <= 0) {
    return 'none';
  }
  const key = 'rgba(0, 0, 0, .3)';
  const ambient = 'rgba(0, 0, 0, .15)';
  if (elevation <= 1) {
    return '0 1px 2px 0 $key, 0 1px 3px 1px $ambient';
  }
  if (elevation <= 3) {
    return '0 1px 2px 0 $key, 0 2px 6px 2px $ambient';
  }
  if (elevation <= 6) {
    return '0 1px 3px 0 $key, 0 4px 8px 3px $ambient';
  }
  if (elevation <= 8) {
    return '0 2px 3px 0 $key, 0 6px 10px 4px $ambient';
  }
  return '0 4px 4px 0 $key, 0 8px 12px 6px $ambient';
}

/// The css `object-fit` of a box fit.
String boxFitCss(funi.BoxFit? fit) => switch (fit) {
  null || funi.BoxFit.scaleDown => 'scale-down',
  funi.BoxFit.fill => 'fill',
  funi.BoxFit.contain => 'contain',
  funi.BoxFit.cover => 'cover',
  // No css equivalent: contain is the closest for a box of the image's
  // aspect ratio.
  funi.BoxFit.fitWidth || funi.BoxFit.fitHeight => 'contain',
  funi.BoxFit.none => 'none',
};

/// The svg paths (24x24, Material Icons, Apache 2.0) of the funi icons, by
/// Flutter name: no icon font to download.
const iconSvgPaths = <String, String>{
  'add': 'M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z',
  'arrow_drop_down': 'm7 10 5 5 5-5z',
  'remove': 'M19 13H5v-2h14v2z',
  'refresh':
      'M17.65 6.35A7.958 7.958 0 0 0 12 4c-4.42 0-7.99 3.58-7.99 8s3.57 8 7.9'
      '9 8c3.73 0 6.84-2.55 7.73-6h-2.08A5.99 5.99 0 0 1 12 18c-3.31 0-6-2.69'
      '-6-6s2.69-6 6-6c1.66 0 3.14.69 4.22 1.78L13 11h7V4l-2.35 2.35z',
  'menu': 'M3 18h18v-2H3v2zm0-5h18v-2H3v2zm0-7v2h18V6H3z',
  'arrow_back': 'M20 11H7.83l5.59-5.59L12 4l-8 8 8 8 1.41-1.41L7.83 13H20v-2z',
  'arrow_forward': 'm12 4-1.41 1.41L16.17 11H4v2h12.17l-5.58 5.59L12 20l8-8z',
  'chevron_right': 'M10 6 8.59 7.41 13.17 12l-4.58 4.59L10 18l6-6z',
  'chevron_left': 'M15.41 7.41 14 6l-6 6 6 6 1.41-1.41L10.83 12z',
  'arrow_drop_up': 'm7 14 5-5 5 5z',
  'calendar_today':
      'M20 3h-1V1h-2v2H7V1H5v2H4c-1.1 0-2 .9-2 2v16c0 1.1.9 2 2 2h16c1.1 0 '
      '2-.9 2-2V5c0-1.1-.9-2-2-2m0 18H4V8h16z',
  'access_time':
      'M11.99 2C6.47 2 2 6.48 2 12s4.47 10 9.99 10C17.52 22 22 17.52 22 '
      '12S17.52 2 11.99 2M12 20c-4.42 0-8-3.58-8-8s3.58-8 8-8 8 3.58 8 8-3.58 '
      '8-8 8m.5-13H11v6l5.25 3.15.75-1.23-4.5-2.67z',
  'home_outlined':
      'm12 5.69 5 4.5V18h-2v-6H9v6H7v-7.81l5-4.5M12 3 2 12h3v8h6v-6h2v6h6v-8h'
      '3L12 3z',
  'article_outlined':
      'M19 5v14H5V5h14m0-2H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2'
      '-2V5c0-1.1-.9-2-2-2z M14 17H7v-2h7v2zm3-4H7v-2h10v2zm0-4H7V7h10v2z',
  'calendar_today_outlined':
      'M20 3h-1V1h-2v2H7V1H5v2H4c-1.1 0-2 .9-2 2v16c0 1.1.9 2 2 2h16c1.1 0 2-'
      '.9 2-2V5c0-1.1-.9-2-2-2zm0 18H4V10h16v11zm0-13H4V5h16v3z',
  'build_outlined':
      'm22.61 18.99-9.08-9.08c.93-2.34.45-5.1-1.44-7C9.79.61 6.21.4 3.66 2.26'
      'L7.5 6.11 6.08 7.52 2.25 3.69C.39 6.23.6 9.82 2.9 12.11c1.86 1.86 4.57'
      ' 2.35 6.89 1.48l9.11 9.11c.39.39 1.02.39 1.41 0l2.3-2.3c.4-.38.4-1.01 '
      '0-1.41zm-3 1.6-9.46-9.46c-.61.45-1.29.72-2 .82-1.36.2-2.79-.21-3.83-1.'
      '25C3.37 9.76 2.93 8.5 3 7.26l3.09 3.09 4.24-4.24-3.09-3.09c1.24-.07 2.'
      '49.37 3.44 1.31a4.469 4.469 0 0 1 1.24 3.96 4.35 4.35 0 0 1-.88 1.96l9'
      '.45 9.45-.88.89z',
  'call_outlined':
      'M6.54 5c.06.89.21 1.76.45 2.59l-1.2 1.2c-.41-1.2-.67-2.47-.76-3.79h1.5'
      '1m9.86 12.02c.85.24 1.72.39 2.6.45v1.49c-1.32-.09-2.59-.35-3.8-.75l1.2'
      '-1.19M7.5 3H4c-.55 0-1 .45-1 1 0 9.39 7.61 17 17 17 .55 0 1-.45 1-1v-3'
      '.49c0-.55-.45-1-1-1-1.24 0-2.45-.2-3.57-.57a.84.84 0 0 0-.31-.05c-.26 '
      '0-.51.1-.71.29l-2.2 2.2a15.149 15.149 0 0 1-6.59-6.59l2.2-2.2c.28-.28.'
      '36-.67.25-1.02A11.36 11.36 0 0 1 8.5 4c0-.55-.45-1-1-1z',
  'info_outlined':
      'M11 7h2v2h-2zm0 4h2v6h-2zm1-9C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48'
      ' 10-10S17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.5'
      '9 8-8 8z',
  'campaign_outlined':
      'M18 11v2h4v-2h-4zm-2 6.61c.96.71 2.21 1.65 3.2 2.39.4-.53.8-1.07 1.2-1'
      '.6-.99-.74-2.24-1.68-3.2-2.4-.4.54-.8 1.08-1.2 1.61zM20.4 5.6c-.4-.53-'
      '.8-1.07-1.2-1.6-.99.74-2.24 1.68-3.2 2.4.4.53.8 1.07 1.2 1.6.96-.72 2.'
      '21-1.65 3.2-2.4zM4 9c-1.1 0-2 .9-2 2v2c0 1.1.9 2 2 2h1v4h2v-4h1l5 3V6L'
      '8 9H4zm5.03 1.71L11 9.53v4.94l-1.97-1.18-.48-.29H4v-2h4.55l.48-.29zM15'
      '.5 12c0-1.33-.58-2.53-1.5-3.35v6.69c.92-.81 1.5-2.01 1.5-3.34z',
  'mail_outlined':
      'M22 6c0-1.1-.9-2-2-2H4c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h16c1.1 0 2-.9 '
      '2-2V6zm-2 0-8 4.99L4 6h16zm0 12H4V8l8 5 8-5v10z',
  'help_outline':
      'M11 18h2v-2h-2v2zm1-16C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S'
      '17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8'
      'zm0-14c-2.21 0-4 1.79-4 4h2c0-1.1.9-2 2-2s2 .9 2 2c0 2-3 1.75-3 5h2c0-'
      '2.25 3-2.5 3-5 0-2.21-1.79-4-4-4z',
  'group_outlined':
      'M9 13.75c-2.34 0-7 1.17-7 3.5V19h14v-1.75c0-2.33-4.66-3.5-7-3.5zM4.34 '
      '17c.84-.58 2.87-1.25 4.66-1.25s3.82.67 4.66 1.25H4.34zM9 12c1.93 0 3.5'
      '-1.57 3.5-3.5S10.93 5 9 5 5.5 6.57 5.5 8.5 7.07 12 9 12zm0-5c.83 0 1.5'
      '.67 1.5 1.5S9.83 10 9 10s-1.5-.67-1.5-1.5S8.17 7 9 7zm7.04 6.81c1.16.8'
      '4 1.96 1.96 1.96 3.44V19h4v-1.75c0-2.02-3.5-3.17-5.96-3.44zM15 12c1.93'
      ' 0 3.5-1.57 3.5-3.5S16.93 5 15 5c-.54 0-1.04.13-1.5.35.63.89 1 1.98 1 '
      '3.15s-.37 2.26-1 3.15c.46.22.96.35 1.5.35z',
  'school_outlined':
      'M12 3 1 9l4 2.18v6L12 21l7-3.82v-6l2-1.09V17h2V9L12 3zm6.82 6L12 12.72'
      ' 5.18 9 12 5.28 18.82 9zM17 15.99l-5 2.73-5-2.73v-3.72L12 15l5-2.73v3.'
      '72z',
  'auto_awesome_outlined':
      'm19 9 1.25-2.75L23 5l-2.75-1.25L19 1l-1.25 2.75L15 5l2.75 1.25zm0 6-1.'
      '25 2.75L15 19l2.75 1.25L19 23l1.25-2.75L23 19l-2.75-1.25zm-7.5-5.5L9 4'
      ' 6.5 9.5 1 12l5.5 2.5L9 20l2.5-5.5L17 12l-5.5-2.5zm-1.51 3.49L9 15.17l'
      '-.99-2.18L5.83 12l2.18-.99L9 8.83l.99 2.18 2.18.99-2.18.99z',
  'notifications_outlined':
      'M12 22c1.1 0 2-.9 2-2h-4c0 1.1.9 2 2 2zm6-6v-5c0-3.07-1.63-5.64-4.5-6.'
      '32V4c0-.83-.67-1.5-1.5-1.5s-1.5.67-1.5 1.5v.68C7.64 5.36 6 7.92 6 11v5'
      'l-2 2v1h16v-1l-2-2zm-2 1H8v-6c0-2.48 1.51-4.5 4-4.5s4 2.02 4 4.5v6z',
  'place_outlined':
      'M12 12c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2zm6-1.8C18 6.57 15.35'
      ' 4 12 4s-6 2.57-6 6.2c0 2.34 1.95 5.44 6 9.14 4.05-3.7 6-6.8 6-9.14zM1'
      '2 2c4.2 0 8 3.22 8 8.2 0 3.32-2.67 7.25-8 11.8-5.33-4.55-8-8.48-8-11.8'
      'C4 5.22 7.8 2 12 2z',
  'search':
      'M15.5 14h-.79l-.28-.27A6.471 6.471 0 0 0 16 9.5 6.5 6.5 0 1 0 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z',
  'person_outline':
      'M12 6c1.1 0 2 .9 2 2s-.9 2-2 2-2-.9-2-2 .9-2 2-2m0 10c2.7 0 5.8 1.29 6 2H6c.23-.72 3.31-2 6-2m0-12C9.79 4 8 5.79 8 8s1.79 4 4 4 4-1.79 4-4-1.79-4-4-4zm0 10c-2.67 0-8 1.34-8 4v3h16v-3c0-2.66-5.33-4-8-4z',
  'visibility_outlined':
      'M12 6a9.77 9.77 0 0 1 8.82 5.5C19.17 14.87 15.79 17 12 17s-7.17-2.13-8.82-5.5A9.77 9.77 0 0 1 12 6m0-2C7 4 2.73 7.11 1 11.5 2.73 15.89 7 19 12 19s9.27-3.11 11-7.5C21.27 7.11 17 4 12 4zm0 5a2.5 2.5 0 0 1 0 5 2.5 2.5 0 0 1 0-5m0-2c-2.48 0-4.5 2.02-4.5 4.5S9.52 16 12 16s4.5-2.02 4.5-4.5S14.48 7 12 7z',
  'visibility_off_outlined':
      'M12 6a9.77 9.77 0 0 1 8.82 5.5 9.647 9.647 0 0 1-2.41 3.12l1.41 1.41c1.39-1.23 2.49-2.77 3.18-4.53C21.27 7.11 17 4 12 4c-1.27 0-2.49.2-3.64.57l1.65 1.65C10.66 6.09 11.32 6 12 6zm-1.07 1.14L13 9.21c.57.25 1.03.71 1.28 1.28l2.07 2.07c.08-.34.14-.7.14-1.07C16.5 9.01 14.48 7 12 7c-.37 0-.72.05-1.07.14zM2.01 3.87l2.68 2.68A11.738 11.738 0 0 0 1 11.5C2.73 15.89 7 19 12 19c1.52 0 2.98-.29 4.32-.82l3.42 3.42 1.41-1.41L3.42 2.45 2.01 3.87zm7.5 7.5 2.61 2.61c-.04.01-.08.02-.12.02a2.5 2.5 0 0 1-2.5-2.5c0-.05.01-.08.01-.13zm-3.4-3.4 1.75 1.75a4.6 4.6 0 0 0-.36 1.78 4.507 4.507 0 0 0 6.27 4.14l.98.98c-.88.24-1.8.38-2.75.38a9.77 9.77 0 0 1-8.82-5.5c.7-1.43 1.72-2.61 2.93-3.53z',
  'check': 'M9 16.17 4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z',
  'close':
      'M19 6.41 17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z',
  'send': 'M2.01 21 23 12 2.01 3 2 10l15 2-15 2z',
  'shopping_cart':
      'M7 18c-1.1 0-1.99.9-1.99 2S5.9 22 7 22s2-.9 2-2-.9-2-2-2zM1 2v2h2l3.6 7.59-1.35 2.45c-.16.28-.25.61-.25.96 0 1.1.9 2 2 2h12v-2H7.42c-.14 0-.25-.11-.25-.25l.03-.12.9-1.63h7.45c.75 0 1.41-.41 1.75-1.03l3.58-6.49A1.003 1.003 0 0 0 20 4H5.21l-.94-2H1zm16 16c-1.1 0-1.99.9-1.99 2s.89 2 1.99 2 2-.9 2-2-.9-2-2-2z',
  'add_shopping_cart':
      'M11 9h2V6h3V4h-3V1h-2v3H8v2h3v3zm-4 9c-1.1 0-1.99.9-1.99 2S5.9 22 7 22s2-.9 2-2-.9-2-2-2zm10 0c-1.1 0-1.99.9-1.99 2s.89 2 1.99 2 2-.9 2-2-.9-2-2-2zm-9.83-3.25.03-.12.9-1.63h7.45c.75 0 1.41-.41 1.75-1.03l3.86-7.01L19.42 4h-.01l-1.1 2-2.76 5H8.53l-.13-.27L6.16 6l-.95-2-.94-2H1v2h2l3.6 7.59-1.35 2.45c-.16.28-.25.61-.25.96 0 1.1.9 2 2 2h12v-2H7.42c-.13 0-.25-.11-.25-.25z',
  'delete_outline':
      'M6 19c0 1.1.9 2 2 2h8c1.1 0 2-.9 2-2V7H6v12zM8 9h8v10H8V9zm7.5-5-1-1h-5l-1 1H5v2h14V4z',
  'park': 'M17 12h2L12 2 5.05 12H7l-3.9 6h6.92v4h3.96v-4H21z',
  'eco':
      'M6.05 8.05c-2.73 2.73-2.73 7.15-.02 9.88 1.47-3.4 4.09-6.24 7.36-7.93-2.77 2.34-4.71 5.61-5.39 9.32 2.6 1.23 5.8.78 7.95-1.37C19.43 14.47 20 4 20 4S9.53 4.57 6.05 8.05z',
  'content_copy':
      'M16 1H4c-1.1 0-2 .9-2 2v14h2V3h12V1zm3 4H8c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h11c1.1 0 2-.9 2-2V7c0-1.1-.9-2-2-2zm0 16H8V7h11v14z',
  'lock_outline':
      'M12 17c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm6-9h-1V6c0-2.76-2.24-5-5-5S7 3.24 7 6v2H6c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V10c0-1.1-.9-2-2-2zM8.9 6c0-1.71 1.39-3.1 3.1-3.1s3.1 1.39 3.1 3.1v2H8.9V6zM18 20H6V10h12v10z',
  'upload_file':
      'M14 2H6c-1.1 0-1.99.9-1.99 2L4 20c0 1.1.89 2 1.99 2H18c1.1 0 2-.9 2-2V8l-6-6zm4 18H6V4h7v5h5v11zM8 15.01l1.41 1.41L11 14.84V19h2v-4.16l1.59 1.59L16 15.01 12.01 11z',
  'crop':
      'M17 15h2V7c0-1.1-.9-2-2-2H9v2h8v8zM7 17V1H5v4H1v2h4v10c0 1.1.9 2 2 2h10v4h2v-4h4v-2H7z',
  'crop_free':
      'M3 5v4h2V5h4V3H5c-1.1 0-2 .9-2 2zm2 10H3v4c0 1.1.9 2 2 2h4v-2H5v-4zm14 4h-4v2h4c1.1 0 2-.9 2-2v-4h-2v4zm0-16h-4v2h4v4h2V5c0-1.1-.9-2-2-2z',
  'download': 'M5 20h14v-2H5v2zM19 9h-4V3H9v6H5l7 7 7-7z',
  'image':
      'M21 19V5c0-1.1-.9-2-2-2H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2zM8.5 13.5l2.5 3.01L14.5 12l4.5 6H5l3.5-4.5z',
  'share':
      'M18 16.08c-.76 0-1.44.3-1.96.77L8.91 12.7c.05-.23.09-.46.09-.7s-.04-.47-.09-.7l7.05-4.11c.54.5 1.25.81 2.04.81 1.66 0 3-1.34 3-3s-1.34-3-3-3-3 1.34-3 3c0 .24.04.47.09.7L8.04 9.81C7.5 9.31 6.79 9 6 9c-1.66 0-3 1.34-3 3s1.34 3 3 3c.79 0 1.5-.31 2.04-.81l7.12 4.16c-.05.21-.08.43-.08.65 0 1.61 1.31 2.92 2.92 2.92s2.92-1.31 2.92-2.92-1.31-2.92-2.92-2.92z',
  'chat_bubble_outline':
      'M20 2H4c-1.1 0-2 .9-2 2v18l4-4h14c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm0 14H6l-2 2V4h16v12z',
  'star':
      'M12 17.27 18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z',
  'event':
      'M17 12h-5v5h5v-5zM16 1v2H8V1H6v2H5c-1.11 0-1.99.9-1.99 2L3 19c0 1.1.89 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2h-1V1h-2zm3 18H5V8h14v11z',
  'question_mark':
      'M11.07 12.85c.77-1.39 2.25-2.21 3.11-3.44.91-1.29.4-3.7-2.18-3.7-1.69 0-2.52 1.28-2.87 2.34L6.54 6.96C7.25 4.83 9.18 3 11.99 3c2.35 0 3.96 1.07 4.78 2.41.7 1.15 1.11 3.3.03 4.9-1.2 1.77-2.35 2.31-2.97 3.45-.25.46-.35.76-.35 2.24h-2.89c-.01-.78-.13-2.05.48-3.15zM14 20c0 1.1-.9 2-2 2s-2-.9-2-2 .9-2 2-2 2 .9 2 2z',
  'edit':
      'M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04a.996.996 0 0 0 0-1.41l-2.34-2.34a.996.996 0 0 0-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z',
  'verified':
      'M23 12l-2.44-2.79.34-3.69-3.61-.82-1.89-3.2L12 2.96 8.6 1.5 6.71 4.69 3.1 5.5l.34 3.7L1 12l2.44 2.79-.34 3.7 3.61.82L8.6 22.5l3.4-1.47 3.4 1.46 1.89-3.19 3.61-.82-.34-3.69L23 12zm-12.91 4.72-3.8-3.81 1.48-1.48 2.32 2.33 5.85-5.87 1.48 1.48-7.33 7.35z',
  'how_to_vote':
      'M18 13h-.68l-2 2h1.91L19 17H5l1.78-2h2.05l-2-2H6l-3 3v4c0 1.1.89 2 1.99 2H19c1.1 0 2-.89 2-2v-4l-3-3zm-1-5.05-4.95 4.95-3.54-3.54 4.95-4.95L17 7.95zm-4.24-5.66L6.39 8.66a.996.996 0 0 0 0 1.41l4.95 4.95c.39.39 1.02.39 1.41 0l6.36-6.36a.996.996 0 0 0 0-1.41L14.16 2.3a.975.975 0 0 0-1.4-.01z',
};

/// The json of structured data in a `<script>`: `</` escaped, so a text of
/// the data cannot close the script.
String jsonLdText(Map<String, Object?> data) =>
    jsonEncode(data).replaceAll('</', r'<\/');

/// The columns of a `ResponsiveGrid`: as many as fit, each at least
/// [minItemWidth] (narrower alone), sharing the row.
String responsiveGridColumnsCss(double minItemWidth) =>
    'repeat(auto-fill, minmax(min(100%, ${pxCss(minItemWidth)}), 1fr))';

/// The `flex` of a child of a `ResponsiveRow`: its share of the width left
/// its flex, shrunk alone on a narrower run, its basis its minimum width.
String responsiveRowChildFlexCss(funi.ResponsiveRowChild child) =>
    '${child.flex} 1 ${pxCss(child.minWidth)}';
