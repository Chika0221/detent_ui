/// Detent desktop components. Values belong to the host; skins own only visuals.
library;

export 'package:forui_lucide/forui_lucide.dart' show FLucideIcons;

export 'src/foundation/theme.dart';
export 'src/foundation/tokens.g.dart';
export 'src/controls/controls.dart';
export 'src/controls/guard.dart' show DetentGuard;
export 'src/inputs/inputs.dart';
export 'src/inputs/annotations.dart';
export 'src/inputs/revision_mark.dart';
export 'src/navigation/navigation.dart';
export 'src/layout/layout.dart';
export 'src/layout/dimension_line.dart';
export 'src/layout/joined_frames.dart'
    show DetentJoinedFrames, DetentJoinedFramesVariant, RenderJoinedFrames;
export 'src/data/data.dart';
export 'src/feedback/feedback.dart';

export 'src/foundation/primitives.dart'
    show
        DetentBox,
        DetentDisplayWindow,
        DetentHatch,
        DetentSurface,
        DetentPlainButton,
        DetentIconAction,
        DetentTile,
        DetentSelectionLamp,
        DetentPopupAnchor,
        DetentPopupController,
        DetentReveal;

export 'src/perforation/perforation.dart';
