/// Which arrangement the home screen uses. Chosen in Settings → Home screen.
///
/// - [nextFocus]: next prayer big, current prayer small above it (default).
/// - [currentFocus]: current prayer big, next prayer small below it.
/// - [classic]: current prayer big, next prayer as one line (original design).
/// - [allTimes]: compact hero plus all six times on one screen, no scrolling.
enum HomeLayout { nextFocus, currentFocus, classic, allTimes }
