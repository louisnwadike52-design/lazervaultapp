/// Date-gated seasonal flags.
///
/// These are CLIENT-SIDE on purpose: there is no server cron to run or fail.
/// The app simply checks the date and stops showing a festive element once its
/// window closes, so a holiday banner cannot linger into February because a job
/// did not fire. The end dates are the defaults the product asked for; a later
/// admin-dashboard setting can override [christmasEndsOn] / [newYearEndsOn]
/// without an app release.
class FestiveSeason {
  const FestiveSeason._();

  /// Christmas / holiday season window. Shows from the 1st of December through
  /// the end of the 4th of January, then stops automatically on the 5th.
  static DateTime christmasEndsOn([int? year]) {
    final now = DateTime.now();
    final endYear = (year ?? (now.month == 12 ? now.year + 1 : now.year));
    // Exclusive upper bound: visible through all of Jan 4, gone on Jan 5.
    return DateTime(endYear, 1, 5);
  }

  /// True while the Christmas or holiday animation should show.
  static bool get showChristmas {
    final now = DateTime.now();
    final start = DateTime(now.month == 1 ? now.year - 1 : now.year, 12, 1);
    return now.isAfter(start) && now.isBefore(christmasEndsOn());
  }

  /// "Welcome to the year" New-Year advert window: the 26th of December through
  /// the end of the 10th of January.
  static DateTime newYearEndsOn([int? year]) {
    final now = DateTime.now();
    final endYear = (year ?? (now.month == 12 ? now.year + 1 : now.year));
    return DateTime(endYear, 1, 11); // visible through Jan 10, gone on Jan 11
  }

  /// True while the "Welcome to the year" advert should show.
  static bool get showNewYear {
    final now = DateTime.now();
    final start = DateTime(now.month == 1 ? now.year - 1 : now.year, 12, 26);
    return now.isAfter(start) && now.isBefore(newYearEndsOn());
  }

  /// The year being welcomed in (the upcoming one in late December, the current
  /// one in early January).
  static int get incomingYear {
    final now = DateTime.now();
    return now.month == 12 ? now.year + 1 : now.year;
  }
}
