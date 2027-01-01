// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get adsSubtitle => 'Video ads shown to users on a trial';

  @override
  String get adsNew => 'New campaign';

  @override
  String get adsEdit => 'Edit campaign';

  @override
  String get adsEmpty => 'No campaign';

  @override
  String get adsCreated => 'Campaign created';

  @override
  String get adsDeactivated =>
      'Campaign deactivated: it has already been shown, so its statistics are kept';

  @override
  String adsDeleteTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get adsDeleteMessage =>
      'If it has already been shown, it will only be deactivated.';

  @override
  String get adsCampaign => 'Campaign';

  @override
  String get adsActive => 'Active';

  @override
  String get adsInactive => 'Inactive';

  @override
  String get adsLive => 'Live';

  @override
  String get adsOutOfPeriod => 'Outside its dates';

  @override
  String get adsAllCountries => 'All';

  @override
  String get adsEndsAt => 'End';

  @override
  String get adsNoLimit => 'No end';

  @override
  String get adsImpressions => 'Impressions';

  @override
  String adsSkipped(int count) {
    return '$count skipped';
  }

  @override
  String get adsRevenue => 'Estimated revenue';

  @override
  String get adsAdvertiser => 'Advertiser';

  @override
  String get adsTitle => 'Title';

  @override
  String get adsVideoUrl => 'Video URL';

  @override
  String get adsVideoUrlHint => 'HLS or MP4 link';

  @override
  String get adsDuration => 'Duration (seconds)';

  @override
  String get adsDurationHint => 'From 1 to 300';

  @override
  String get adsSkippableAfter => 'Skippable after (seconds)';

  @override
  String get adsSkippableAfterHint => 'Leave empty to prevent skipping';

  @override
  String get adsSkippableInvalid => 'Must be less than the duration';

  @override
  String get adsClickUrl => '“Learn more” link';

  @override
  String get adsTargetCountries => 'Target countries';

  @override
  String get adsTargetCountriesHint => 'No country selected = shown everywhere';

  @override
  String get adsCpm => 'CPM';

  @override
  String get adsCpmHint => 'Revenue per 1000 impressions';

  @override
  String get adsWeight => 'Weight';

  @override
  String get adsWeightHint => 'From 1 to 100; 2 = shown twice as often as 1';

  @override
  String get genresTitle => 'Genres';

  @override
  String genresSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genres in total',
      one: '1 genre in total',
      zero: 'No genres',
    );
    return '$_temp0';
  }

  @override
  String get genresNew => 'New genre';

  @override
  String get genresSearch => 'Search a genre…';

  @override
  String get genresEmpty => 'No genre found';

  @override
  String get genresCreateTitle => 'Create a genre';

  @override
  String genresEditTitle(String name) {
    return 'Edit “$name”';
  }

  @override
  String get genresSlug => 'Slug';

  @override
  String get genresCreated => 'Genre created';

  @override
  String get genresUpdated => 'Genre updated';

  @override
  String get genresActivate => 'Activate';

  @override
  String get genresDeactivate => 'Deactivate';

  @override
  String get personsTitle => 'People';

  @override
  String personsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people in total',
      one: '1 person in total',
      zero: 'No people',
    );
    return '$_temp0';
  }

  @override
  String get personsNew => 'New person';

  @override
  String get personsSearch => 'Search a person…';

  @override
  String get personsEmpty => 'No person found';

  @override
  String get personsCreateTitle => 'New person';

  @override
  String personsEditTitle(String name) {
    return 'Edit “$name”';
  }

  @override
  String get personsBio => 'Biography';

  @override
  String get personsCreated => 'Person created';

  @override
  String get personsUpdated => 'Person updated';

  @override
  String get personsRoleDirector => 'Director';

  @override
  String get personsRoleActor => 'Actor';

  @override
  String get personsInvalidUrl => 'Invalid URL';

  @override
  String get countriesTitle => 'Countries';

  @override
  String countriesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count countries in total',
      one: '1 country in total',
      zero: 'No countries',
    );
    return '$_temp0';
  }

  @override
  String get countriesNew => 'New country';

  @override
  String get countriesSearch => 'Search a country…';

  @override
  String get countriesEmpty => 'No country found';

  @override
  String get countriesCreateTitle => 'Create a country';

  @override
  String countriesEditTitle(String name) {
    return 'Edit “$name”';
  }

  @override
  String get countriesCode => 'ISO code';

  @override
  String get countriesCodeHint => 'E.g. CI, FR';

  @override
  String get countriesCodeInvalid => '2 letters expected (ISO 3166-1)';

  @override
  String get countriesZone => 'Zone';

  @override
  String get countriesZoneAfrica => 'Africa';

  @override
  String get countriesZoneInternational => 'International';

  @override
  String get countriesCreated => 'Country created';

  @override
  String get countriesUpdated => 'Country updated';

  @override
  String catalogDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get genresDeleteMessage => 'The genre will be permanently removed.';

  @override
  String get personsDeleteMessage =>
      'The person, their photo and their links to contents will be permanently deleted.';

  @override
  String get countriesDeleteMessage =>
      'Permanent deletion. Not possible if a content or a producer uses this country.';

  @override
  String get personsPhoto => 'Photo';

  @override
  String get appName => 'IviStream Admin';

  @override
  String get appTagline => 'Administration area';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonUpdate => 'Update';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSearch => 'Search…';

  @override
  String get commonActions => 'Actions';

  @override
  String get commonStatus => 'Status';

  @override
  String get commonActive => 'Active';

  @override
  String get commonInactive => 'Inactive';

  @override
  String get commonAll => 'All';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonName => 'Name';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonPhone => 'Phone';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonCountry => 'Country';

  @override
  String get commonRole => 'Role';

  @override
  String get commonCreatedAt => 'Created on';

  @override
  String get commonDetails => 'Details';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonFilters => 'Filters';

  @override
  String get commonClearFilters => 'Reset';

  @override
  String get commonNoData => 'No data';

  @override
  String get commonNoResults => 'No results match your search';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonNotAvailable => 'N/A';

  @override
  String get commonSaved => 'Changes saved';

  @override
  String get commonCreated => 'Item created successfully';

  @override
  String get commonDeleted => 'Item deleted';

  @override
  String get commonOperationFailed => 'The operation failed';

  @override
  String get commonRequiredField => 'Required field';

  @override
  String get commonInvalidEmail => 'Invalid email address';

  @override
  String get commonInvalidNumber => 'Invalid number';

  @override
  String commonPageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String commonTotalItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get commonPickImage => 'Click to add an image';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonImageLoadFailed => 'Unable to load this image';

  @override
  String get commonSelectAtLeastOne => 'Please select at least one item';

  @override
  String commonSearchIn(String label) {
    return 'Search in $label…';
  }

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navUsers => 'Users';

  @override
  String get navContents => 'Contents';

  @override
  String get navGenres => 'Genres';

  @override
  String get navProducers => 'Producers';

  @override
  String get navPersons => 'People';

  @override
  String get navCountries => 'Countries';

  @override
  String get navRevenues => 'Revenues';

  @override
  String get navTeam => 'Admin team';

  @override
  String get navSectionCatalog => 'Catalog';

  @override
  String get navSectionCommunity => 'Community';

  @override
  String get navSectionFinance => 'Finance';

  @override
  String get navSectionAdmin => 'Administration';

  @override
  String get navCollapse => 'Collapse menu';

  @override
  String get navExpand => 'Expand menu';

  @override
  String get authTitle => 'Welcome back';

  @override
  String get authSubtitle => 'Sign in to the IviStream administration area';

  @override
  String get authEmail => 'Email address';

  @override
  String get authPassword => 'Password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authSignOutConfirmTitle => 'Sign out?';

  @override
  String get authSignOutConfirmMessage =>
      'You will need to enter your credentials again to access the dashboard.';

  @override
  String get authSignedOut => 'You are signed out';

  @override
  String get authSessionExpired =>
      'Your session has expired, please sign in again';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authHeroTitle => 'Run your streaming platform';

  @override
  String get authHeroSubtitle =>
      'Contents, producers, subscribers and revenues: all in one place.';

  @override
  String get roleSuperAdmin => 'Super admin';

  @override
  String get roleContentManager => 'Content manager';

  @override
  String get roleFinanceManager => 'Finance manager';

  @override
  String get roleSupportAgent => 'Support agent';

  @override
  String get roleAnalyst => 'Analyst';

  @override
  String get errorNetwork =>
      'Unable to connect. Check your network and try again.';

  @override
  String get errorUnauthorized => 'Session expired, please sign in again.';

  @override
  String get errorServer =>
      'The server encountered an error. Please try again later.';

  @override
  String get errorUnknown => 'An unexpected error occurred.';

  @override
  String get errorTitle => 'Oops, something went wrong';

  @override
  String get themeLight => 'Light theme';

  @override
  String get themeDark => 'Dark theme';

  @override
  String get themeSystem => 'System theme';

  @override
  String get languageLabel => 'Language';

  @override
  String get uploadChooseVideo => 'Choose a video file';

  @override
  String get uploadPreparing => 'Preparing upload…';

  @override
  String get uploadProcessing =>
      'File sent — processing (a few minutes depending on size)…';

  @override
  String get uploadReady => 'Video ready';

  @override
  String get uploadReplace => 'Replace';

  @override
  String get uploadFailed => 'Upload failed';

  @override
  String get uploadTooLong =>
      'Processing is taking too long — check the status later.';

  @override
  String get uploadProcessingFailed => 'Video processing failed.';

  @override
  String get contentTypeMovie => 'Movie';

  @override
  String get contentTypeSeries => 'Series';

  @override
  String get contentTypeDocumentary => 'Documentary';

  @override
  String get contentTypeShort => 'Short film';

  @override
  String get contentStatusDraft => 'Draft';

  @override
  String get contentStatusProcessing => 'Processing';

  @override
  String get contentStatusPublished => 'Published';

  @override
  String get contentStatusArchived => 'Archived';

  @override
  String get trialStatusAvailable => 'Available';

  @override
  String get trialStatusActive => 'Trial running';

  @override
  String get trialStatusExpired => 'Expired';

  @override
  String get trialStatusConverted => 'Converted';

  @override
  String get navFeatured => 'Featured';

  @override
  String get navAds => 'Ads';

  @override
  String get navPlans => 'Plans';

  @override
  String get navVideoLibrary => 'Video library';

  @override
  String get contentStatusScheduled => 'Scheduled';

  @override
  String get navWithdrawals => 'Withdrawals';

  @override
  String get commonImageFormat =>
      'Unsupported format: choose a JPEG, PNG or WebP image';

  @override
  String get commonImageTooLarge => 'Image too large (5 MB maximum)';

  @override
  String get contentsAccess => 'Access';

  @override
  String get contentsActors => 'Actors';

  @override
  String get contentsAddEpisode => 'Add an episode';

  @override
  String get contentsAddPreview => 'Add a preview';

  @override
  String get contentsAddSeason => 'Add a season';

  @override
  String get contentsAddSubtitle => 'Fill in the movie or series details';

  @override
  String get contentsAddTitle => 'New content';

  @override
  String get contentsAddTrailer => 'Add a trailer';

  @override
  String get contentsAddVideo => 'Add the video';

  @override
  String get contentsArchive => 'Archive';

  @override
  String get contentsArchiveMessage =>
      'The content will no longer be visible to users.';

  @override
  String contentsArchiveTitle(String title) {
    return 'Archive “$title”?';
  }

  @override
  String get contentsArchived => 'Content archived';

  @override
  String get contentsAvailability => 'Availability';

  @override
  String get contentsAvailabilityExclusive => 'Exclusive to some countries';

  @override
  String get contentsAvailabilityGlobal => 'Available everywhere';

  @override
  String get contentsBack => 'Back';

  @override
  String get contentsBanner => 'Banner';

  @override
  String get contentsColumnContent => 'Content';

  @override
  String get contentsCreated => 'Content created successfully';

  @override
  String get contentsDirectors => 'Directors';

  @override
  String get contentsEditTitle => 'Edit content';

  @override
  String get contentsEmpty => 'No content yet';

  @override
  String contentsEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
      zero: 'No episodes',
    );
    return '$_temp0';
  }

  @override
  String get contentsEpisodeFillFirst =>
      'Enter the episode number and title to upload the video.';

  @override
  String get contentsEpisodeNumber => 'Episode number';

  @override
  String get contentsEpisodeTitle => 'Episode title';

  @override
  String get contentsMainVideo => 'Main video';

  @override
  String get contentsMaturity => 'Audience';

  @override
  String get contentsNew => 'New content';

  @override
  String get contentsNewPerson => 'New person';

  @override
  String get contentsNewPersonHint => 'Then add them to the cast';

  @override
  String get contentsNoRentalPrice => 'No rental price set';

  @override
  String get contentsNoRevenue => 'No revenue recorded yet';

  @override
  String get contentsNoSeason => 'No seasons yet';

  @override
  String get contentsNoVideo => 'No videos yet';

  @override
  String get contentsOriginCountry => 'Country of origin';

  @override
  String contentsPayoutLine(String minutes, String rentals) {
    return '$minutes min · $rentals rentals';
  }

  @override
  String get contentsPersonBio => 'Biography';

  @override
  String get contentsPersonCreated => 'Person created';

  @override
  String get contentsPoster => 'Poster';

  @override
  String get contentsPreviews => 'Previews';

  @override
  String get contentsProducer => 'Producer';

  @override
  String get contentsPublish => 'Publish';

  @override
  String get contentsPublishMessage => 'The content will be visible to users.';

  @override
  String contentsPublishTitle(String title) {
    return 'Publish “$title”?';
  }

  @override
  String get contentsPublished => 'Content published';

  @override
  String get contentsPublishedAt => 'Published on';

  @override
  String get contentsReleaseYear => 'Release year';

  @override
  String get contentsRentals => 'Rentals';

  @override
  String get contentsSearchHint => 'Search by title…';

  @override
  String get contentsSeasonCreated => 'Season created';

  @override
  String contentsSeasonLabel(int number) {
    return 'Season $number';
  }

  @override
  String get contentsSeasonNumber => 'Season number';

  @override
  String get contentsSectionCast => 'Cast';

  @override
  String get contentsSectionDistribution => 'Distribution';

  @override
  String get contentsSectionGeneral => 'General information';

  @override
  String get contentsSectionInfo => 'Information';

  @override
  String get contentsSectionPromo => 'Trailers & previews';

  @override
  String get contentsSectionRevenue => 'Revenue & rental';

  @override
  String get contentsSectionSeasons => 'Seasons & episodes';

  @override
  String get contentsSectionVisuals => 'Visuals';

  @override
  String contentsStatAverage(String value) {
    return 'avg. $value';
  }

  @override
  String get contentsStatCompletion => 'Completion rate';

  @override
  String get contentsStatViewers => 'Unique viewers';

  @override
  String get contentsStatViews => 'Total views';

  @override
  String get contentsStatWatchTime => 'Watch time';

  @override
  String get contentsSynopsis => 'Synopsis';

  @override
  String get contentsTitle => 'Title';

  @override
  String get contentsTitleOptional => 'Title (optional)';

  @override
  String get contentsTotalEarned => 'Total paid out';

  @override
  String get contentsTrailers => 'Trailers';

  @override
  String get contentsType => 'Type';

  @override
  String get contentsUnknownPeriod => 'Unknown period';

  @override
  String get contentsVideoFile => 'Video file';

  @override
  String get contentsVideoTitleOptional => 'Title (optional)';

  @override
  String get contentsVideoUploaded => 'Video uploaded and ready';

  @override
  String get contentsAccessFree => 'Free';

  @override
  String get contentsAccessPremium => 'Premium';

  @override
  String get contentsAccessRental => 'Rental';

  @override
  String get contentsMaturityAll => 'All audiences';

  @override
  String get contentsVideoRoleMain => 'Main';

  @override
  String get contentsVideoRoleTrailer => 'Trailer';

  @override
  String get contentsVideoRolePreview => 'Preview';

  @override
  String get contentsVideoRoleRecap => 'Recap';

  @override
  String get contentsVideoReady => 'Ready';

  @override
  String get contentsVideoFailed => 'Failed';

  @override
  String get contentsVideoNone => 'No video';

  @override
  String get contentsVideoProcessing => 'Processing';

  @override
  String get contentsSourceSubscription => 'Subscriptions';

  @override
  String get contentsSourceRental => 'Rentals';

  @override
  String get contentsSourceAdvertising => 'Advertising';

  @override
  String get contentsPublishNow => 'Now';

  @override
  String get contentsSchedule => 'Schedule';

  @override
  String get contentsReschedule => 'Publish / reschedule';

  @override
  String get contentsScheduleDate => 'Release date';

  @override
  String get contentsScheduleHint =>
      'The content will be published automatically on this date.';

  @override
  String get contentsScheduleInvalid => 'Choose a future date';

  @override
  String get contentsScheduled => 'Publication scheduled';

  @override
  String get contentsScheduledFor => 'Release scheduled for';

  @override
  String get contentsUnschedule => 'Unschedule';

  @override
  String contentsUnscheduleTitle(String title) {
    return 'Cancel the release of “$title”?';
  }

  @override
  String get contentsUnscheduleMessage => 'The content will go back to draft.';

  @override
  String get contentsUnscheduled => 'Schedule cancelled';

  @override
  String get contentsAvailabilityGlobalHint =>
      'Available in every country. Edit the content to restrict it.';

  @override
  String get contentsAddCountries => 'Add countries';

  @override
  String get contentsNoCountry =>
      'No country allowed: the content is not visible anywhere';

  @override
  String get contentsRentalPrices => 'Rental prices by zone';

  @override
  String get contentsRentalPricesHint =>
      'Offered to users without a paid subscription, trial included. No price for their zone means no rental';

  @override
  String get contentsRentalPricesSeriesHint =>
      'Series are rented by season, without a paid subscription (trial included). The price below applies to any season without its own price';

  @override
  String contentsSeasonPrices(int number) {
    return 'Season $number prices';
  }

  @override
  String get contentsSeasonPricesEmptyHint =>
      'Leave empty to use the series default price';

  @override
  String contentsPriceByDefault(String price) {
    return '$price (default)';
  }

  @override
  String get contentsRentalPricesEmptyHint => 'Leave empty to remove the price';

  @override
  String get contentsRentalDuration => 'Rental duration';

  @override
  String get contentsRentalDurationHours => 'Rental duration (hours)';

  @override
  String get contentsEditSeason => 'Edit season';

  @override
  String get contentsEditEpisode => 'Edit episode';

  @override
  String get contentsEpisodeCreated => 'Episode created';

  @override
  String get contentsCreateWithoutVideo => 'Create without video';

  @override
  String get contentsPosterUrl => 'Poster URL';

  @override
  String get contentsThumbnailUrl => 'Thumbnail URL';

  @override
  String get contentsAvailableAt => 'Available from';

  @override
  String get contentsAvailableAtHint =>
      'Leave empty for immediate availability';

  @override
  String contentsAvailableFrom(String date) {
    return 'available on $date';
  }

  @override
  String get contentsNewFile => 'New file';

  @override
  String get contentsExistingVideo => 'Existing video';

  @override
  String get contentsVideoAttached => 'Video attached';

  @override
  String get contentsLibrary => 'Library';

  @override
  String get contentsMuxAssets => 'Mux account';

  @override
  String get contentsLibrarySubtitle =>
      'Videos ready to be reused and Mux assets to import';

  @override
  String get contentsLibraryEmpty => 'No video available';

  @override
  String get contentsUseVideo => 'Use';

  @override
  String get contentsImportVideo => 'Import';

  @override
  String get contentsVideoImported => 'Video imported';

  @override
  String get contentsVideoAlreadyImported => 'Imported';

  @override
  String contentsVideoUsedBy(String titles) {
    return 'Used by: $titles';
  }

  @override
  String get contentsVideoUnused => 'Not used';

  @override
  String get contentsLoadMore => 'Load more';

  @override
  String get contentsMarkers => 'Playback markers';

  @override
  String get contentsMarkersHint =>
      'Format m:ss or h:mm:ss. Leave empty to remove a marker.';

  @override
  String get contentsMarkersInvalid => 'Expected format: m:ss or h:mm:ss';

  @override
  String get contentsMarkersTooLong => 'Exceeds the video duration';

  @override
  String get contentsIntroStart => 'Intro start';

  @override
  String get contentsIntroEnd => 'Intro end';

  @override
  String get contentsCreditsStart => 'End credits start';

  @override
  String get contentsIntroBothRequired => 'Fill in both intro start and end';

  @override
  String get contentsIntroOrder => 'The end must be after the start';

  @override
  String get contentsCreditsOrder => 'Credits must start after the intro';

  @override
  String get dashboardTitle => 'Overview';

  @override
  String get dashboardSubtitle => 'Key platform figures in real time';

  @override
  String get dashboardUsers => 'Users';

  @override
  String dashboardActiveUsers(String count) {
    return '$count active';
  }

  @override
  String get dashboardProducers => 'Producers';

  @override
  String get dashboardContents => 'Contents';

  @override
  String dashboardPublished(String count) {
    return '$count published';
  }

  @override
  String get dashboardViews => 'Total views';

  @override
  String get dashboardWatchTime => 'Watch time';

  @override
  String get dashboardSubscriptions => 'Active subscriptions';

  @override
  String get dashboardRentals => 'Rentals';

  @override
  String get dashboardRecentUsers => 'Latest sign-ups';

  @override
  String get dashboardRecentContents => 'Latest contents';

  @override
  String get dashboardNoUsers => 'No sign-ups yet';

  @override
  String get dashboardNoContents => 'No contents yet';

  @override
  String get dashboardSeeAll => 'See all';

  @override
  String get dashboardPublicationRate => 'Publication rate';

  @override
  String get dashboardActivationRate => 'Activation rate';

  @override
  String get featuredSubtitle => 'Contents highlighted on the app home page';

  @override
  String get featuredNew => 'Feature a content';

  @override
  String get featuredEdit => 'Edit featured content';

  @override
  String get featuredEmpty => 'No featured content';

  @override
  String get featuredCreated => 'Content featured';

  @override
  String get featuredRemoved => 'Featured content removed';

  @override
  String featuredRemoveTitle(String title) {
    return 'Remove “$title” from featured?';
  }

  @override
  String get featuredRemoveMessage =>
      'The content stays published, it is just no longer featured.';

  @override
  String get featuredContent => 'Content';

  @override
  String get featuredContentHint => 'Published or scheduled contents only';

  @override
  String get featuredStartsAt => 'Start';

  @override
  String get featuredStartsAtHint => 'Leave empty to start now';

  @override
  String get featuredEndsAt => 'End';

  @override
  String get featuredEndsAtHint => 'Leave empty for no end date';

  @override
  String get featuredNoEnd => 'No end';

  @override
  String get featuredInvalidPeriod => 'The end must be after the start';

  @override
  String get featuredPosition => 'Position';

  @override
  String get featuredPositionHint => '1 = shown first';

  @override
  String get featuredPinned => 'Pinned';

  @override
  String get featuredPinnedHint => 'Shown to every profile';

  @override
  String get featuredStateActive => 'Active';

  @override
  String get featuredStateUpcoming => 'Upcoming';

  @override
  String get featuredStateExpired => 'Expired';

  @override
  String get featuredFilterCurrent => 'Active and upcoming';

  @override
  String get plansSubtitle => 'Offers sold to users, by duration and zone';

  @override
  String get plansNew => 'New plan';

  @override
  String get plansEdit => 'Edit plan';

  @override
  String get plansEmpty => 'No plan';

  @override
  String get plansCreated => 'Plan created';

  @override
  String get plansPlan => 'Plan';

  @override
  String get plansType => 'Type';

  @override
  String get plansPrice => 'Price';

  @override
  String get plansBenefits => 'Benefits';

  @override
  String get plansSubscribers => 'Subscribers';

  @override
  String plansTotalSubscriptions(int count) {
    return '$count subscriptions in total';
  }

  @override
  String plansScreensCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count screens',
      one: '$count screen',
    );
    return '$_temp0';
  }

  @override
  String get plansOfflineShort => 'offline';

  @override
  String get plansAllZones => 'All zones';

  @override
  String get plansOnSale => 'On sale';

  @override
  String get plansOffSale => 'Off sale';

  @override
  String get plansOnSaleHint =>
      'Current subscribers keep their access if the plan is withdrawn';

  @override
  String get plansAutomatic => 'Automatic';

  @override
  String get plansTypeBasic => 'Basic';

  @override
  String get plansTypePremium => 'Premium';

  @override
  String get plansTypeTrial => 'Trial';

  @override
  String get plansInterval => 'Duration';

  @override
  String get plansIntervalDaily => '1 day';

  @override
  String get plansIntervalWeekly => '1 week';

  @override
  String get plansIntervalMonthly => '1 month';

  @override
  String get plansIntervalQuarterly => '3 months';

  @override
  String get plansIntervalSemiannually => '6 months';

  @override
  String get plansIntervalAnnually => '1 year';

  @override
  String get plansDescription => 'Description';

  @override
  String get plansQuality => 'Maximum quality';

  @override
  String get plansMaxProfiles => 'Number of profiles';

  @override
  String get plansMaxScreens => 'Simultaneous screens';

  @override
  String get plansCountInvalid => 'Between 1 and 10';

  @override
  String get plansOffline => 'Offline downloads';

  @override
  String get plansPriceHint => 'Applies to new purchases only';

  @override
  String get plansUniqueHint =>
      'Only one plan on sale per type, duration and zone';

  @override
  String get plansLockedHint =>
      'Plan already subscribed to: type, duration and zone can no longer change';

  @override
  String get plansTrialHint =>
      'Trial plan assigned automatically: its offer and price are fixed';

  @override
  String plansForeignCurrency(String currency) {
    return 'Price in $currency, wrongly charged as XOF. Withdraw this plan from sale and create one in XOF';
  }

  @override
  String plansDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get plansDeleteMessage =>
      'This plan never had a subscriber: it will be permanently deleted.';

  @override
  String get plansWithdrawMessage =>
      'This plan has already been subscribed to: it will only be withdrawn from sale, without affecting its subscribers.';

  @override
  String get plansWithdraw => 'Withdraw from sale';

  @override
  String get plansWithdrawn => 'Plan withdrawn from sale';

  @override
  String get producersTitle => 'Producers';

  @override
  String get producersSubtitle =>
      'Production companies, verification and teams';

  @override
  String get producersAdd => 'New producer';

  @override
  String get producersSearchHint => 'Search by name…';

  @override
  String get producersColumnProducer => 'Producer';

  @override
  String get producersColumnVerified => 'Verification';

  @override
  String get producersVerified => 'Verified';

  @override
  String get producersNotVerified => 'Not verified';

  @override
  String get producersVerify => 'Verify';

  @override
  String get producersUnverify => 'Remove verification';

  @override
  String get producersVerifiedSuccess => 'Producer verified';

  @override
  String get producersUnverifiedSuccess => 'Verification removed';

  @override
  String get producersEmpty => 'No producers found';

  @override
  String get producersCreateTitle => 'New producer';

  @override
  String producersEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get producersOriginCountry => 'Country of origin';

  @override
  String get producersContact => 'Contact';

  @override
  String get producersCreated => 'Producer created';

  @override
  String get producersUpdated => 'Producer updated';

  @override
  String get producersSlug => 'Slug';

  @override
  String get producersContents => 'Contents';

  @override
  String producersTeam(int count) {
    return 'Team ($count)';
  }

  @override
  String get producersNoMembers => 'No team members';

  @override
  String get producersAddMember => 'Add a member';

  @override
  String get producersMemberLastName => 'Last name';

  @override
  String get producersMemberFirstName => 'First name';

  @override
  String get producersMemberAdded => 'Invitation sent';

  @override
  String get producersMemberRemoved => 'Member removed';

  @override
  String get producersRemoveMember => 'Remove member';

  @override
  String get producersRemoveMemberTitle => 'Remove this member?';

  @override
  String producersRemoveMemberMessage(String name) {
    return '$name will be removed from the producer\'s team.';
  }

  @override
  String get producersOwnerHint =>
      'The owner is assigned through a dedicated access and replaces the current owner.';

  @override
  String get producersRoleOwner => 'Owner';

  @override
  String get producersRoleManager => 'Manager';

  @override
  String get producersRoleAccountant => 'Accountant';

  @override
  String get producersRoleViewer => 'Viewer';

  @override
  String get producersLogoUrl => 'Logo URL';

  @override
  String get producersInviteLinkTitle => 'Email not sent';

  @override
  String producersInviteLinkMessage(String email) {
    return 'The invitation was created, but the email could not be sent. Share this link with $email: it will not be shown again.';
  }

  @override
  String get producersInviteLinkCopy => 'Copy link';

  @override
  String get producersInviteLinkCopied => 'Link copied';

  @override
  String get revenuesTitle => 'Revenues';

  @override
  String get revenuesSubtitle => 'Turnover, breakdown and producer payouts';

  @override
  String get revenuesTabOverview => 'Overview';

  @override
  String get revenuesTabProducers => 'Producers';

  @override
  String get revenuesTabPayouts => 'Payouts';

  @override
  String get revenuesTotalGross => 'Gross revenue';

  @override
  String get revenuesProducerShare => 'Producers\' share';

  @override
  String get revenuesPlatformShare => 'Platform share';

  @override
  String get revenuesPendingPayouts => 'Pending payouts';

  @override
  String revenuesPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payouts',
      one: '1 payout',
      zero: 'No payouts',
    );
    return '$_temp0';
  }

  @override
  String get revenuesMonthlyTitle => 'Monthly trend';

  @override
  String get revenuesMonthlySubtitle => 'Gross revenue by source';

  @override
  String get revenuesBySourceTitle => 'Breakdown by source';

  @override
  String get revenuesNoData => 'No revenue data yet';

  @override
  String get revenuesSourceSubscription => 'Subscriptions';

  @override
  String get revenuesSourceRental => 'Rentals';

  @override
  String get revenuesSourceAdvertising => 'Advertising';

  @override
  String get revenuesProducersTitle => 'Revenue by producer';

  @override
  String get revenuesNoProducers => 'No producer revenue';

  @override
  String get revenuesColProducer => 'Producer';

  @override
  String get revenuesColGross => 'Gross';

  @override
  String get revenuesColProducerShare => 'Producer share';

  @override
  String get revenuesColPlatformShare => 'Platform share';

  @override
  String get revenuesColSource => 'Source';

  @override
  String get revenuesColPeriod => 'Period';

  @override
  String get revenuesColAmount => 'Amount';

  @override
  String get revenuesNoPayouts => 'No payouts match these filters';

  @override
  String get revenuesFilterStatus => 'Status';

  @override
  String get revenuesFilterProducer => 'Producer';

  @override
  String get revenuesStatusPending => 'Pending';

  @override
  String get revenuesStatusCalculated => 'Calculated';

  @override
  String get revenuesStatusApproved => 'Approved';

  @override
  String get revenuesStatusPaid => 'Paid';

  @override
  String get revenuesStatusDisputed => 'Disputed';

  @override
  String get revenuesActionApprove => 'Approve';

  @override
  String get revenuesActionDispute => 'Dispute';

  @override
  String get revenuesActionDetails => 'View details';

  @override
  String get revenuesApproveTitle => 'Approve this payout?';

  @override
  String revenuesApproveMessage(String amount, String producer) {
    return 'The $amount payout to $producer will be approved for payment.';
  }

  @override
  String get revenuesDisputeTitle => 'Dispute this payout?';

  @override
  String get revenuesDisputeMessage =>
      'The payout will be on hold until the dispute is resolved.';

  @override
  String get revenuesPaymentRef => 'Transfer reference';

  @override
  String get revenuesApproved => 'Payout approved';

  @override
  String get revenuesDisputed => 'Payout disputed';

  @override
  String revenuesPayoutTitle(String producer) {
    return 'Payout — $producer';
  }

  @override
  String get revenuesGross => 'Gross revenue';

  @override
  String get revenuesPlatformPart => 'Platform share';

  @override
  String get revenuesProducerPart => 'Producer share';

  @override
  String get revenuesWatchMinutes => 'Minutes watched';

  @override
  String get revenuesRentals => 'Rentals';

  @override
  String get revenuesPaidAt => 'Paid on';

  @override
  String revenuesDetailsByContent(int count) {
    return 'Breakdown by content ($count)';
  }

  @override
  String revenuesDetailMinutes(String value) {
    return '$value min';
  }

  @override
  String revenuesDetailRentals(int count) {
    return '$count rentals';
  }

  @override
  String revenuesDetailAds(int count) {
    return '$count ad impressions';
  }

  @override
  String revenuesPeriod(String start, String end) {
    return '$start → $end';
  }

  @override
  String revenuesPlatformPct(String pct, String amount) {
    return '$pct — $amount';
  }

  @override
  String revenuesEstimatedPart(String amount) {
    return 'including $amount estimated';
  }

  @override
  String get revenuesMonthsTitle => 'Month by month';

  @override
  String get revenuesMonthsSubtitle =>
      'A finished month must be finalized before producers can withdraw their share';

  @override
  String get revenuesColMonth => 'Month';

  @override
  String get revenuesEstimated => 'Estimated';

  @override
  String get revenuesFinalized => 'Finalized';

  @override
  String revenuesMonthDetails(String month) {
    return 'Revenue for $month';
  }

  @override
  String get revenuesMonthUnallocated => 'Unallocated subscriptions';

  @override
  String get revenuesMonthUnallocatedHint =>
      'No minutes watched by subscribers: this amount stays with the platform';

  @override
  String get revenuesMonthLines => 'By producer';

  @override
  String get revenuesMonthNoLines => 'No producer share this month';

  @override
  String get revenuesMonthFinalizedHint =>
      'Current calculation. Finalized amounts are in the Payouts tab.';

  @override
  String get revenuesFinalize => 'Finalize this month';

  @override
  String get revenuesRecompute => 'Recompute this month';

  @override
  String revenuesFinalizeTitle(String month) {
    return 'Finalize $month?';
  }

  @override
  String revenuesFinalizeSummary(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payouts will be created',
      one: '1 payout will be created',
      zero: 'No payout will be created',
    );
    return '$_temp0, for a total of $amount.';
  }

  @override
  String revenuesFinalizeKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payouts already approved, paid or disputed are unchanged.',
      one: '1 payout already approved, paid or disputed is unchanged.',
    );
    return '$_temp0';
  }

  @override
  String revenuesFinalizeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count previous payouts will be removed.',
      one: '1 previous payout will be removed.',
    );
    return '$_temp0';
  }

  @override
  String get revenuesFinalizeEffect =>
      'These amounts become available for withdrawal by producers.';

  @override
  String get revenuesFinalizeDone => 'Payouts computed';

  @override
  String get revenuesColEstimated => 'Estimated part';

  @override
  String get revenuesColSharePct => 'Platform rate';

  @override
  String get revenuesShareEdit => 'Edit platform rate';

  @override
  String get revenuesShareHint => 'Applies to months not yet finalized';

  @override
  String get revenuesShareLabel => 'Share kept by the platform (%)';

  @override
  String get revenuesShareInvalid => 'Number between 0 and 100';

  @override
  String get teamTitle => 'Admin team';

  @override
  String get teamSubtitle => 'Manage access to the dashboard';

  @override
  String get teamTabMembers => 'Members';

  @override
  String get teamTabInvitations => 'Invitations';

  @override
  String get teamInvite => 'Invite a member';

  @override
  String get teamSearchHint => 'Search a member…';

  @override
  String get teamNoMembers => 'No members found';

  @override
  String get teamNoInvitations => 'No pending invitations';

  @override
  String get teamColMember => 'Member';

  @override
  String get teamColLastLogin => 'Last sign-in';

  @override
  String get teamNever => 'Never';

  @override
  String get teamChangeRole => 'Change role';

  @override
  String get teamDeactivate => 'Deactivate';

  @override
  String get teamReactivate => 'Reactivate';

  @override
  String get teamRemove => 'Remove';

  @override
  String get teamRemoveTitle => 'Remove this member?';

  @override
  String teamRemoveMessage(String name) {
    return '$name will lose access to the admin dashboard.';
  }

  @override
  String get teamDeactivateTitle => 'Deactivate this member?';

  @override
  String teamDeactivateMessage(String name) {
    return '$name won\'t be able to sign in until reactivated.';
  }

  @override
  String get teamRoleUpdated => 'Role updated';

  @override
  String get teamMemberUpdated => 'Member updated';

  @override
  String get teamMemberRemoved => 'Member removed';

  @override
  String get teamInviteTitle => 'Invite a member';

  @override
  String get teamInviteSubtitle => 'An invitation email will be sent';

  @override
  String get teamInviteSend => 'Send invitation';

  @override
  String get teamInviteSent => 'Invitation sent';

  @override
  String get teamCancelInvitation => 'Cancel invitation';

  @override
  String get teamCancelInvitationTitle => 'Cancel this invitation?';

  @override
  String teamCancelInvitationMessage(String email) {
    return '$email will no longer be able to use this link.';
  }

  @override
  String get teamInvitationCancelled => 'Invitation cancelled';

  @override
  String get teamInvitationExpired => 'Expired';

  @override
  String teamInvitationExpires(String date) {
    return 'Expires on $date';
  }

  @override
  String teamInvitedBy(String name) {
    return 'Invited by $name';
  }

  @override
  String get usersTitle => 'Users';

  @override
  String get usersSubtitle => 'Manage subscriber accounts, trials and access';

  @override
  String get usersSearchHint => 'Search by name or email…';

  @override
  String get usersColumnUser => 'User';

  @override
  String get usersColumnTrial => 'Trial';

  @override
  String get usersColumnSignedUp => 'Signed up';

  @override
  String get usersFilterStatus => 'Status';

  @override
  String get usersFilterTrial => 'Trial';

  @override
  String get usersEmpty => 'No users found';

  @override
  String get usersNoName => 'No name';

  @override
  String get usersActionDetails => 'View details';

  @override
  String get usersActionActivate => 'Activate';

  @override
  String get usersActionDeactivate => 'Deactivate';

  @override
  String get usersActionExtendTrial => 'Extend trial';

  @override
  String usersActivateTitle(String name) {
    return 'Activate $name?';
  }

  @override
  String usersDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get usersActivateMessage => 'The user will be able to sign in again.';

  @override
  String get usersDeactivateMessage =>
      'The user won\'t be able to sign in while the account is deactivated.';

  @override
  String get usersActivated => 'User activated';

  @override
  String get usersDeactivated => 'User deactivated';

  @override
  String get usersExtendTrialTitle => 'Extend trial';

  @override
  String usersExtendTrialFor(String name) {
    return 'For $name';
  }

  @override
  String get usersExtendTrialDays => 'Number of days';

  @override
  String get usersExtendTrialDaysError => 'Enter a number between 1 and 365';

  @override
  String get usersExtendTrialSubmit => 'Extend';

  @override
  String usersTrialExtended(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Trial extended by $days days',
      one: 'Trial extended by 1 day',
    );
    return '$_temp0';
  }

  @override
  String get usersId => 'Identifier';

  @override
  String get usersEmailVerified => 'Email verified';

  @override
  String get usersTrialEnd => 'Trial ends';

  @override
  String get usersSignedUpAt => 'Signed up';

  @override
  String get usersLastSignIn => 'Last sign-in';

  @override
  String get usersPayments => 'Payments';

  @override
  String get usersSubscription => 'Subscription';

  @override
  String usersSubscriptionExpires(String date) {
    return 'Expires on $date';
  }

  @override
  String usersProfiles(int count) {
    return 'Profiles ($count)';
  }

  @override
  String get usersProfilePrimary => 'Primary';

  @override
  String get usersProfileChild => 'Child';

  @override
  String get usersNoSubscription => 'No active subscription';

  @override
  String get withdrawalsSubtitle =>
      'Producer requests and Mobile Money transfers';

  @override
  String get withdrawalsEmpty => 'No withdrawal matches these filters';

  @override
  String get withdrawalsProducer => 'Producer';

  @override
  String get withdrawalsAmountLabel => 'Amount';

  @override
  String withdrawalsAmount(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String withdrawalsAmountRange(String min, String max) {
    return 'Between $min and $max';
  }

  @override
  String get withdrawalsAmountInvalid =>
      'Whole amount, between the minimum and the available balance';

  @override
  String get withdrawalsAccount => 'Receiving account';

  @override
  String get withdrawalsAccountHint => 'Producer\'s Mobile Money account';

  @override
  String get withdrawalsEditAccount => 'Edit receiving account';

  @override
  String get withdrawalsNoAccount => 'Not set';

  @override
  String get withdrawalsAccountRequired =>
      'Set the producer\'s receiving account before sending money.';

  @override
  String withdrawalsTooLow(String min) {
    return 'Available balance too low: the minimum is $min. Only finalized months can be withdrawn.';
  }

  @override
  String get withdrawalsMethod => 'Operator';

  @override
  String get withdrawalsPhoneInvalid =>
      'International format expected, e.g. +2250700000101';

  @override
  String get withdrawalsHolder => 'Account holder (optional)';

  @override
  String get withdrawalsHolderInvalid => 'At least 2 characters';

  @override
  String get withdrawalsAvailable => 'Available';

  @override
  String get withdrawalsCredited => 'Finalized months';

  @override
  String get withdrawalsReserved => 'Pending withdrawals';

  @override
  String get withdrawalsWithdrawn => 'Already paid out';

  @override
  String get withdrawalsDirect => 'Direct payout';

  @override
  String get withdrawalsDirectHint =>
      'Without a producer request: money is sent immediately';

  @override
  String get withdrawalsNoteOptional => 'Note (optional)';

  @override
  String get withdrawalsNote => 'Note';

  @override
  String get withdrawalsSendTitle => 'Send the money?';

  @override
  String withdrawalsSendMessage(
    String amount,
    String name,
    String method,
    String phone,
  ) {
    return '$amount will be sent to $name on $method $phone. A transfer cannot be cancelled once sent.';
  }

  @override
  String get withdrawalsSendNow => 'Send';

  @override
  String get withdrawalsTheProducer => 'this producer';

  @override
  String get withdrawalsApproveTitle => 'Approve and send the money?';

  @override
  String get withdrawalsResendTitle => 'Retry the transfer?';

  @override
  String get withdrawalsApprove => 'Approve and send';

  @override
  String get withdrawalsResend => 'Retry sending';

  @override
  String get withdrawalsReject => 'Reject';

  @override
  String get withdrawalsRefresh => 'Check status';

  @override
  String get withdrawalsResolve => 'Resolve manually';

  @override
  String get withdrawalsCancel => 'Cancel withdrawal';

  @override
  String get withdrawalsSent => 'Transfer sent, awaiting operator confirmation';

  @override
  String get withdrawalsReceived => 'Transfer received by the producer';

  @override
  String withdrawalsSendFailed(String reason) {
    return 'The transfer did not go through: $reason';
  }

  @override
  String get withdrawalsRejected => 'Request rejected';

  @override
  String get withdrawalsCancelled =>
      'Withdrawal cancelled, amount returned to the balance';

  @override
  String get withdrawalsResolved => 'Withdrawal resolved';

  @override
  String get withdrawalsUncertain =>
      'The outcome of the last attempt is unknown: the money may have been sent. Check with the provider, then resolve manually.';

  @override
  String get withdrawalsUnknownTitle => 'No response from the server';

  @override
  String get withdrawalsUnknownMessage =>
      'The payout may have been created and sent. Check the withdrawals list before trying again, otherwise the producer could be paid twice.';

  @override
  String get withdrawalsCancelTitle => 'Cancel this withdrawal?';

  @override
  String get withdrawalsCancelMessage =>
      'The amount will be returned to the producer\'s balance.';

  @override
  String get withdrawalsRejectTitle => 'Reject the request';

  @override
  String get withdrawalsRejectHint =>
      'The amount is returned to the producer\'s balance';

  @override
  String get withdrawalsReason => 'Rejection reason';

  @override
  String get withdrawalsTextTooShort => 'At least 3 characters';

  @override
  String get withdrawalsResolveHint =>
      'After checking with the payment provider';

  @override
  String get withdrawalsOutcome => 'Observed outcome';

  @override
  String get withdrawalsOutcomeSucceeded => 'The money was received';

  @override
  String get withdrawalsOutcomeFailed => 'The money was not sent';

  @override
  String get withdrawalsOutcomeFailedHint =>
      'The amount will become available again: if the money had in fact been sent, the producer could be paid twice.';

  @override
  String get withdrawalsComment => 'What was checked';

  @override
  String get withdrawalsReferenceOptional => 'Operator reference (optional)';

  @override
  String get withdrawalsReference => 'Operator reference';

  @override
  String withdrawalsDetailsTitle(String producer) {
    return 'Withdrawal — $producer';
  }

  @override
  String get withdrawalsFee => 'Fees (platform)';

  @override
  String get withdrawalsOrigin => 'Origin';

  @override
  String get withdrawalsByAdmin => 'Direct payout';

  @override
  String get withdrawalsByProducer => 'Producer request';

  @override
  String get withdrawalsRequestedAt => 'Created on';

  @override
  String get withdrawalsReviewedAt => 'Reviewed on';

  @override
  String get withdrawalsSentAt => 'Sent on';

  @override
  String get withdrawalsCompletedAt => 'Completed on';

  @override
  String get withdrawalsProvider => 'Provider';

  @override
  String get withdrawalsLastMessage => 'Last message';

  @override
  String withdrawalsProviderBalance(String provider, String balance) {
    return 'Transfer account balance ($provider): $balance';
  }

  @override
  String withdrawalsProviderUnavailable(String reason) {
    return 'Transfer account balance unavailable: $reason';
  }

  @override
  String get withdrawalsStatusRequested => 'To review';

  @override
  String get withdrawalsStatusApproved => 'To send';

  @override
  String get withdrawalsStatusProcessing => 'Processing';

  @override
  String get withdrawalsStatusSucceeded => 'Paid';

  @override
  String get withdrawalsStatusFailed => 'Failed';

  @override
  String get withdrawalsStatusRejected => 'Rejected';

  @override
  String get withdrawalsStatusCancelled => 'Cancelled';
}
