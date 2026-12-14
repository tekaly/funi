/// funi's own layouts: no Flutter equivalent, a css layout both renderers
/// give, so a page rendered on the server is laid out before any script.
///
/// `ResponsiveGrid`: as many columns as fit (css grid's `auto-fill`).
/// `ResponsiveRow`: children side by side while they fit, of different widths
/// (css flex-wrap).
library;

export 'src/primitives.dart'
    show
        ResponsiveGrid,
        ResponsiveRow,
        ResponsiveRowChild,
        responsiveGridColumns,
        responsiveRowRuns;
