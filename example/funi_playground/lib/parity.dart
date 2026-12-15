/// The reports of the parity mode of the playground (`?parity`): the boxes
/// of a page as one renderer lays it out, read and compared by
/// `tool/parity.dart`. Pure Dart, no renderer.
library;

export 'src/parity.dart'
    show
        ParityBox,
        ParityDifference,
        ParityDifferenceKind,
        ParityReport,
        PlaygroundParity,
        compareParityReports,
        parityPageId,
        parityReportPrefix;
