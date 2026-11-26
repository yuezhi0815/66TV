import 'package:flauncher/l10n/app_localizations.dart';

/// Maps the built-in default category names (stored as English literals in the
/// database) to their localized display names. User-defined names pass through
/// unchanged. Logic comparisons must always use the raw DB name, never this.
String localizedCategoryName(String name, AppLocalizations localizations) {
  if (name == 'Favorites') return localizations.sectionFavorites;
  if (name == 'TV Apps') return localizations.tvApplications;
  if (name == 'Non-TV Apps') return localizations.nonTvApplications;
  if (name == 'Movies & Shows') return localizations.sectionMoviesShows;
  if (name == 'Music') return localizations.sectionMusic;
  if (name == 'Games') return localizations.sectionGames;
  if (name == 'Entertainment') return localizations.sectionEntertainment;
  if (name == 'Live TV') return localizations.sectionLiveTv;
  if (name == 'Sports') return localizations.sectionSports;
  if (name == 'News') return localizations.sectionNews;
  if (name == 'Tools') return localizations.sectionTools;
  return name;
}
