// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get adsSubtitle =>
      'Publicités vidéo diffusées aux utilisateurs en période d\'essai';

  @override
  String get adsNew => 'Nouvelle campagne';

  @override
  String get adsEdit => 'Modifier la campagne';

  @override
  String get adsEmpty => 'Aucune campagne';

  @override
  String get adsCreated => 'Campagne créée';

  @override
  String get adsDeactivated =>
      'Campagne désactivée : elle a déjà été diffusée, ses statistiques sont conservées';

  @override
  String adsDeleteTitle(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get adsDeleteMessage =>
      'Si elle a déjà été diffusée, elle sera seulement désactivée.';

  @override
  String get adsCampaign => 'Campagne';

  @override
  String get adsActive => 'Actives';

  @override
  String get adsInactive => 'Inactives';

  @override
  String get adsLive => 'En diffusion';

  @override
  String get adsOutOfPeriod => 'Hors période';

  @override
  String get adsAllCountries => 'Tous';

  @override
  String get adsEndsAt => 'Fin';

  @override
  String get adsNoLimit => 'Sans fin';

  @override
  String get adsImpressions => 'Impressions';

  @override
  String adsSkipped(int count) {
    return '$count passées';
  }

  @override
  String get adsRevenue => 'Revenu estimé';

  @override
  String get adsAdvertiser => 'Annonceur';

  @override
  String get adsTitle => 'Titre';

  @override
  String get adsVideoUrl => 'URL de la vidéo';

  @override
  String get adsVideoUrlHint => 'Lien HLS ou MP4';

  @override
  String get adsDuration => 'Durée (secondes)';

  @override
  String get adsDurationHint => 'De 1 à 300';

  @override
  String get adsSkippableAfter => 'Passable après (secondes)';

  @override
  String get adsSkippableAfterHint =>
      'Laissez vide pour empêcher de passer la publicité';

  @override
  String get adsSkippableInvalid => 'Doit être inférieur à la durée';

  @override
  String get adsClickUrl => 'Lien « En savoir plus »';

  @override
  String get adsTargetCountries => 'Pays ciblés';

  @override
  String get adsTargetCountriesHint => 'Aucun pays choisi = diffusée partout';

  @override
  String get adsCpm => 'CPM';

  @override
  String get adsCpmHint => 'Revenu pour 1000 impressions';

  @override
  String get adsWeight => 'Poids';

  @override
  String get adsWeightHint =>
      'De 1 à 100 ; 2 = diffusée deux fois plus souvent que 1';

  @override
  String get genresTitle => 'Genres';

  @override
  String genresSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genres au total',
      one: '1 genre au total',
      zero: 'Aucun genre',
    );
    return '$_temp0';
  }

  @override
  String get genresNew => 'Nouveau genre';

  @override
  String get genresSearch => 'Rechercher un genre…';

  @override
  String get genresEmpty => 'Aucun genre trouvé';

  @override
  String get genresCreateTitle => 'Créer un genre';

  @override
  String genresEditTitle(String name) {
    return 'Modifier « $name »';
  }

  @override
  String get genresSlug => 'Slug';

  @override
  String get genresCreated => 'Genre créé';

  @override
  String get genresUpdated => 'Genre mis à jour';

  @override
  String get genresActivate => 'Activer';

  @override
  String get genresDeactivate => 'Désactiver';

  @override
  String get personsTitle => 'Personnes';

  @override
  String personsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes au total',
      one: '1 personne au total',
      zero: 'Aucune personne',
    );
    return '$_temp0';
  }

  @override
  String get personsNew => 'Nouvelle personne';

  @override
  String get personsSearch => 'Rechercher une personne…';

  @override
  String get personsEmpty => 'Aucune personne trouvée';

  @override
  String get personsCreateTitle => 'Nouvelle personne';

  @override
  String personsEditTitle(String name) {
    return 'Modifier « $name »';
  }

  @override
  String get personsBio => 'Biographie';

  @override
  String get personsCreated => 'Personne créée';

  @override
  String get personsUpdated => 'Personne mise à jour';

  @override
  String get personsRoleDirector => 'Réalisateur';

  @override
  String get personsRoleActor => 'Acteur';

  @override
  String get personsInvalidUrl => 'URL invalide';

  @override
  String get countriesTitle => 'Pays';

  @override
  String countriesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pays au total',
      one: '1 pays au total',
      zero: 'Aucun pays',
    );
    return '$_temp0';
  }

  @override
  String get countriesNew => 'Nouveau pays';

  @override
  String get countriesSearch => 'Rechercher un pays…';

  @override
  String get countriesEmpty => 'Aucun pays trouvé';

  @override
  String get countriesCreateTitle => 'Créer un pays';

  @override
  String countriesEditTitle(String name) {
    return 'Modifier « $name »';
  }

  @override
  String get countriesCode => 'Code ISO';

  @override
  String get countriesCodeHint => 'Ex. CI, FR';

  @override
  String get countriesCodeInvalid => '2 lettres attendues (ISO 3166-1)';

  @override
  String get countriesZone => 'Zone';

  @override
  String get countriesZoneAfrica => 'Afrique';

  @override
  String get countriesZoneInternational => 'International';

  @override
  String get countriesCreated => 'Pays créé';

  @override
  String get countriesUpdated => 'Pays mis à jour';

  @override
  String catalogDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get genresDeleteMessage => 'Le genre sera retiré définitivement.';

  @override
  String get personsDeleteMessage =>
      'La personne, sa photo et ses liens avec les contenus seront supprimés définitivement.';

  @override
  String get countriesDeleteMessage =>
      'Suppression définitive. Impossible si le pays est utilisé par un contenu ou un producteur.';

  @override
  String get personsPhoto => 'Photo';

  @override
  String get appName => 'IviStream Admin';

  @override
  String get appTagline => 'Espace administration';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get commonCreate => 'Créer';

  @override
  String get commonUpdate => 'Mettre à jour';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonSearch => 'Rechercher…';

  @override
  String get commonActions => 'Actions';

  @override
  String get commonStatus => 'Statut';

  @override
  String get commonActive => 'Actif';

  @override
  String get commonInactive => 'Inactif';

  @override
  String get commonAll => 'Tous';

  @override
  String get commonYes => 'Oui';

  @override
  String get commonNo => 'Non';

  @override
  String get commonName => 'Nom';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonPhone => 'Téléphone';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonCountry => 'Pays';

  @override
  String get commonRole => 'Rôle';

  @override
  String get commonCreatedAt => 'Créé le';

  @override
  String get commonDetails => 'Détails';

  @override
  String get commonRefresh => 'Actualiser';

  @override
  String get commonFilters => 'Filtres';

  @override
  String get commonClearFilters => 'Réinitialiser';

  @override
  String get commonNoData => 'Aucune donnée';

  @override
  String get commonNoResults =>
      'Aucun résultat ne correspond à votre recherche';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonUnknown => 'Inconnu';

  @override
  String get commonNotAvailable => 'N/A';

  @override
  String get commonSaved => 'Modifications enregistrées';

  @override
  String get commonCreated => 'Élément créé avec succès';

  @override
  String get commonDeleted => 'Élément supprimé';

  @override
  String get commonOperationFailed => 'L\'opération a échoué';

  @override
  String get commonRequiredField => 'Champ obligatoire';

  @override
  String get commonInvalidEmail => 'Adresse email invalide';

  @override
  String get commonInvalidNumber => 'Nombre invalide';

  @override
  String commonPageOf(int page, int total) {
    return 'Page $page sur $total';
  }

  @override
  String commonTotalItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
      zero: 'Aucun élément',
    );
    return '$_temp0';
  }

  @override
  String get commonPickImage => 'Cliquez pour ajouter une image';

  @override
  String get commonRemove => 'Retirer';

  @override
  String get commonImageLoadFailed => 'Impossible de charger cette image';

  @override
  String get commonSelectAtLeastOne =>
      'Veuillez sélectionner au moins un élément';

  @override
  String commonSearchIn(String label) {
    return 'Rechercher dans $label…';
  }

  @override
  String get navDashboard => 'Tableau de bord';

  @override
  String get navUsers => 'Utilisateurs';

  @override
  String get navContents => 'Contenus';

  @override
  String get navGenres => 'Genres';

  @override
  String get navProducers => 'Producteurs';

  @override
  String get navPersons => 'Personnes';

  @override
  String get navCountries => 'Pays';

  @override
  String get navRevenues => 'Revenus';

  @override
  String get navTeam => 'Équipe admin';

  @override
  String get navSectionCatalog => 'Catalogue';

  @override
  String get navSectionCommunity => 'Communauté';

  @override
  String get navSectionFinance => 'Finance';

  @override
  String get navSectionAdmin => 'Administration';

  @override
  String get navCollapse => 'Réduire le menu';

  @override
  String get navExpand => 'Déplier le menu';

  @override
  String get authTitle => 'Bienvenue';

  @override
  String get authSubtitle =>
      'Connectez-vous à l\'espace d\'administration IviStream';

  @override
  String get authEmail => 'Adresse email';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authSignOut => 'Déconnexion';

  @override
  String get authSignOutConfirmTitle => 'Se déconnecter ?';

  @override
  String get authSignOutConfirmMessage =>
      'Vous devrez saisir à nouveau vos identifiants pour accéder au tableau de bord.';

  @override
  String get authSignedOut => 'Vous êtes déconnecté';

  @override
  String get authSessionExpired =>
      'Votre session a expiré, veuillez vous reconnecter';

  @override
  String get authShowPassword => 'Afficher le mot de passe';

  @override
  String get authHidePassword => 'Masquer le mot de passe';

  @override
  String get authHeroTitle => 'Pilotez votre plateforme de streaming';

  @override
  String get authHeroSubtitle =>
      'Contenus, producteurs, abonnés et revenus : tout au même endroit.';

  @override
  String get roleSuperAdmin => 'Super admin';

  @override
  String get roleContentManager => 'Gestionnaire de contenu';

  @override
  String get roleFinanceManager => 'Gestionnaire financier';

  @override
  String get roleSupportAgent => 'Agent support';

  @override
  String get roleAnalyst => 'Analyste';

  @override
  String get errorNetwork =>
      'Connexion impossible. Vérifiez votre réseau et réessayez.';

  @override
  String get errorUnauthorized => 'Session expirée, veuillez vous reconnecter.';

  @override
  String get errorServer =>
      'Le serveur a rencontré une erreur. Réessayez plus tard.';

  @override
  String get errorUnknown => 'Une erreur inattendue est survenue.';

  @override
  String get errorTitle => 'Oups, quelque chose s\'est mal passé';

  @override
  String get themeLight => 'Thème clair';

  @override
  String get themeDark => 'Thème sombre';

  @override
  String get themeSystem => 'Thème système';

  @override
  String get languageLabel => 'Langue';

  @override
  String get uploadChooseVideo => 'Choisir un fichier vidéo';

  @override
  String get uploadPreparing => 'Préparation de l\'envoi…';

  @override
  String get uploadProcessing =>
      'Fichier envoyé — traitement en cours (quelques minutes selon la taille)…';

  @override
  String get uploadReady => 'Vidéo prête';

  @override
  String get uploadReplace => 'Remplacer';

  @override
  String get uploadFailed => 'Échec de l\'envoi';

  @override
  String get uploadTooLong =>
      'Traitement trop long — vérifiez le statut plus tard.';

  @override
  String get uploadProcessingFailed => 'Le traitement de la vidéo a échoué.';

  @override
  String get contentTypeMovie => 'Film';

  @override
  String get contentTypeSeries => 'Série';

  @override
  String get contentTypeDocumentary => 'Documentaire';

  @override
  String get contentTypeShort => 'Court-métrage';

  @override
  String get contentStatusDraft => 'Brouillon';

  @override
  String get contentStatusProcessing => 'En traitement';

  @override
  String get contentStatusPublished => 'Publié';

  @override
  String get contentStatusArchived => 'Archivé';

  @override
  String get trialStatusAvailable => 'Disponible';

  @override
  String get trialStatusActive => 'Essai en cours';

  @override
  String get trialStatusExpired => 'Expiré';

  @override
  String get trialStatusConverted => 'Converti';

  @override
  String get navFeatured => 'À la une';

  @override
  String get navAds => 'Publicités';

  @override
  String get navPlans => 'Abonnements';

  @override
  String get navVideoLibrary => 'Vidéothèque';

  @override
  String get contentStatusScheduled => 'Programmé';

  @override
  String get navWithdrawals => 'Retraits';

  @override
  String get commonImageFormat =>
      'Format non accepté : choisissez une image JPEG, PNG ou WebP';

  @override
  String get commonImageTooLarge => 'Image trop lourde (5 Mo maximum)';

  @override
  String get contentsAccess => 'Accès';

  @override
  String get contentsActors => 'Acteurs';

  @override
  String get contentsAddEpisode => 'Ajouter un épisode';

  @override
  String get contentsAddPreview => 'Ajouter un aperçu';

  @override
  String get contentsAddSeason => 'Ajouter une saison';

  @override
  String get contentsAddSubtitle =>
      'Renseignez les informations du film ou de la série';

  @override
  String get contentsAddTitle => 'Nouveau contenu';

  @override
  String get contentsAddTrailer => 'Ajouter une bande-annonce';

  @override
  String get contentsAddVideo => 'Ajouter la vidéo';

  @override
  String get contentsArchive => 'Archiver';

  @override
  String get contentsArchiveMessage =>
      'Le contenu ne sera plus visible par les utilisateurs.';

  @override
  String contentsArchiveTitle(String title) {
    return 'Archiver « $title » ?';
  }

  @override
  String get contentsArchived => 'Contenu archivé';

  @override
  String get contentsAvailability => 'Zone de disponibilité';

  @override
  String get contentsAvailabilityExclusive => 'Exclusif à certains pays';

  @override
  String get contentsAvailabilityGlobal => 'Disponible partout';

  @override
  String get contentsBack => 'Retour';

  @override
  String get contentsBanner => 'Bannière';

  @override
  String get contentsColumnContent => 'Contenu';

  @override
  String get contentsCreated => 'Contenu créé avec succès';

  @override
  String get contentsDirectors => 'Réalisation';

  @override
  String get contentsEditTitle => 'Modifier le contenu';

  @override
  String get contentsEmpty => 'Aucun contenu pour le moment';

  @override
  String contentsEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes',
      one: '1 épisode',
      zero: 'Aucun épisode',
    );
    return '$_temp0';
  }

  @override
  String get contentsEpisodeFillFirst =>
      'Renseignez le numéro et le titre de l\'épisode pour pouvoir envoyer la vidéo.';

  @override
  String get contentsEpisodeNumber => 'Numéro d\'épisode';

  @override
  String get contentsEpisodeTitle => 'Titre de l\'épisode';

  @override
  String get contentsMainVideo => 'Vidéo principale';

  @override
  String get contentsMaturity => 'Public cible';

  @override
  String get contentsNew => 'Nouveau contenu';

  @override
  String get contentsNewPerson => 'Nouvelle personne';

  @override
  String get contentsNewPersonHint => 'Ajoutez-la ensuite au casting';

  @override
  String get contentsNoRentalPrice => 'Aucun prix de location défini';

  @override
  String get contentsNoRevenue => 'Aucun revenu enregistré pour le moment';

  @override
  String get contentsNoSeason => 'Aucune saison pour le moment';

  @override
  String get contentsNoVideo => 'Aucune vidéo pour le moment';

  @override
  String get contentsOriginCountry => 'Pays d\'origine';

  @override
  String contentsPayoutLine(String minutes, String rentals) {
    return '$minutes min · $rentals locations';
  }

  @override
  String get contentsPersonBio => 'Biographie';

  @override
  String get contentsPersonCreated => 'Personne créée';

  @override
  String get contentsPoster => 'Affiche';

  @override
  String get contentsPreviews => 'Aperçus';

  @override
  String get contentsProducer => 'Producteur';

  @override
  String get contentsPublish => 'Publier';

  @override
  String get contentsPublishMessage =>
      'Le contenu sera visible par les utilisateurs.';

  @override
  String contentsPublishTitle(String title) {
    return 'Publier « $title » ?';
  }

  @override
  String get contentsPublished => 'Contenu publié';

  @override
  String get contentsPublishedAt => 'Publié le';

  @override
  String get contentsReleaseYear => 'Année de sortie';

  @override
  String get contentsRentals => 'Locations';

  @override
  String get contentsSearchHint => 'Rechercher par titre…';

  @override
  String get contentsSeasonCreated => 'Saison créée';

  @override
  String contentsSeasonLabel(int number) {
    return 'Saison $number';
  }

  @override
  String get contentsSeasonNumber => 'Numéro de saison';

  @override
  String get contentsSectionCast => 'Casting';

  @override
  String get contentsSectionDistribution => 'Diffusion';

  @override
  String get contentsSectionGeneral => 'Informations générales';

  @override
  String get contentsSectionInfo => 'Informations';

  @override
  String get contentsSectionPromo => 'Bandes-annonces & aperçus';

  @override
  String get contentsSectionRevenue => 'Revenus & location';

  @override
  String get contentsSectionSeasons => 'Saisons & épisodes';

  @override
  String get contentsSectionVisuals => 'Visuels';

  @override
  String contentsStatAverage(String value) {
    return 'moy. $value';
  }

  @override
  String get contentsStatCompletion => 'Taux de complétion';

  @override
  String get contentsStatViewers => 'Spectateurs uniques';

  @override
  String get contentsStatViews => 'Vues totales';

  @override
  String get contentsStatWatchTime => 'Temps de visionnage';

  @override
  String get contentsSynopsis => 'Synopsis';

  @override
  String get contentsTitle => 'Titre';

  @override
  String get contentsTitleOptional => 'Titre (optionnel)';

  @override
  String get contentsTotalEarned => 'Total reversé';

  @override
  String get contentsTrailers => 'Bandes-annonces';

  @override
  String get contentsType => 'Type';

  @override
  String get contentsUnknownPeriod => 'Période inconnue';

  @override
  String get contentsVideoFile => 'Fichier vidéo';

  @override
  String get contentsVideoTitleOptional => 'Titre (optionnel)';

  @override
  String get contentsVideoUploaded => 'Vidéo envoyée et prête';

  @override
  String get contentsAccessFree => 'Gratuit';

  @override
  String get contentsAccessPremium => 'Premium';

  @override
  String get contentsAccessRental => 'Location';

  @override
  String get contentsMaturityAll => 'Tout public';

  @override
  String get contentsVideoRoleMain => 'Principale';

  @override
  String get contentsVideoRoleTrailer => 'Bande-annonce';

  @override
  String get contentsVideoRolePreview => 'Aperçu';

  @override
  String get contentsVideoRoleRecap => 'Résumé';

  @override
  String get contentsVideoReady => 'Prête';

  @override
  String get contentsVideoFailed => 'Échec';

  @override
  String get contentsVideoNone => 'Aucune vidéo';

  @override
  String get contentsVideoProcessing => 'En traitement';

  @override
  String get contentsSourceSubscription => 'Abonnements';

  @override
  String get contentsSourceRental => 'Locations';

  @override
  String get contentsSourceAdvertising => 'Publicité';

  @override
  String get contentsPublishNow => 'Maintenant';

  @override
  String get contentsSchedule => 'Programmer';

  @override
  String get contentsReschedule => 'Publier / reprogrammer';

  @override
  String get contentsScheduleDate => 'Date de sortie';

  @override
  String get contentsScheduleHint =>
      'Le contenu sera publié automatiquement à cette date.';

  @override
  String get contentsScheduleInvalid => 'Choisissez une date future';

  @override
  String get contentsScheduled => 'Publication programmée';

  @override
  String get contentsScheduledFor => 'Sortie prévue le';

  @override
  String get contentsUnschedule => 'Déprogrammer';

  @override
  String contentsUnscheduleTitle(String title) {
    return 'Annuler la sortie de « $title » ?';
  }

  @override
  String get contentsUnscheduleMessage => 'Le contenu repassera en brouillon.';

  @override
  String get contentsUnscheduled => 'Programmation annulée';

  @override
  String get contentsAvailabilityGlobalHint =>
      'Disponible dans tous les pays. Pour le restreindre, modifiez le contenu.';

  @override
  String get contentsAddCountries => 'Ajouter des pays';

  @override
  String get contentsNoCountry =>
      'Aucun pays autorisé : le contenu n\'est visible nulle part';

  @override
  String get contentsRentalPrices => 'Prix de location par zone';

  @override
  String get contentsRentalPricesHint =>
      'Proposés aux utilisateurs sans abonnement payant, essai compris. Sans prix pour leur zone, pas de location';

  @override
  String get contentsRentalPricesSeriesHint =>
      'Une série se loue par saison, sans abonnement payant (essai compris). Le prix ci-dessous vaut pour toute saison sans prix propre';

  @override
  String contentsSeasonPrices(int number) {
    return 'Prix de la saison $number';
  }

  @override
  String get contentsSeasonPricesEmptyHint =>
      'Laissez vide pour reprendre le prix par défaut de la série';

  @override
  String contentsPriceByDefault(String price) {
    return '$price (par défaut)';
  }

  @override
  String get contentsRentalPricesEmptyHint =>
      'Laissez vide pour retirer le prix';

  @override
  String get contentsRentalDuration => 'Durée de location';

  @override
  String get contentsRentalDurationHours => 'Durée de location (heures)';

  @override
  String get contentsEditSeason => 'Modifier la saison';

  @override
  String get contentsEditEpisode => 'Modifier l\'épisode';

  @override
  String get contentsEpisodeCreated => 'Épisode créé';

  @override
  String get contentsCreateWithoutVideo => 'Créer sans vidéo';

  @override
  String get contentsPosterUrl => 'URL de l\'affiche';

  @override
  String get contentsThumbnailUrl => 'URL de la miniature';

  @override
  String get contentsAvailableAt => 'Disponible à partir du';

  @override
  String get contentsAvailableAtHint =>
      'Laissez vide pour une disponibilité immédiate';

  @override
  String contentsAvailableFrom(String date) {
    return 'disponible le $date';
  }

  @override
  String get contentsNewFile => 'Nouveau fichier';

  @override
  String get contentsExistingVideo => 'Vidéo existante';

  @override
  String get contentsVideoAttached => 'Vidéo rattachée';

  @override
  String get contentsLibrary => 'Bibliothèque';

  @override
  String get contentsMuxAssets => 'Compte Mux';

  @override
  String get contentsLibrarySubtitle =>
      'Vidéos prêtes à être réutilisées et assets Mux à importer';

  @override
  String get contentsLibraryEmpty => 'Aucune vidéo disponible';

  @override
  String get contentsUseVideo => 'Utiliser';

  @override
  String get contentsImportVideo => 'Importer';

  @override
  String get contentsVideoImported => 'Vidéo importée';

  @override
  String get contentsVideoAlreadyImported => 'Importée';

  @override
  String contentsVideoUsedBy(String titles) {
    return 'Utilisée par : $titles';
  }

  @override
  String get contentsVideoUnused => 'Non utilisée';

  @override
  String get contentsLoadMore => 'Charger plus';

  @override
  String get contentsMarkers => 'Marqueurs de lecture';

  @override
  String get contentsMarkersHint =>
      'Format m:ss ou h:mm:ss. Laissez vide pour retirer un marqueur.';

  @override
  String get contentsMarkersInvalid => 'Format attendu : m:ss ou h:mm:ss';

  @override
  String get contentsMarkersTooLong => 'Dépasse la durée de la vidéo';

  @override
  String get contentsIntroStart => 'Début de l\'intro';

  @override
  String get contentsIntroEnd => 'Fin de l\'intro';

  @override
  String get contentsCreditsStart => 'Début du générique de fin';

  @override
  String get contentsIntroBothRequired =>
      'Renseignez le début et la fin de l\'intro';

  @override
  String get contentsIntroOrder => 'La fin doit être après le début';

  @override
  String get contentsCreditsOrder =>
      'Le générique doit commencer après l\'intro';

  @override
  String get dashboardTitle => 'Vue d\'ensemble';

  @override
  String get dashboardSubtitle =>
      'Les chiffres clés de la plateforme en temps réel';

  @override
  String get dashboardUsers => 'Utilisateurs';

  @override
  String dashboardActiveUsers(String count) {
    return '$count actifs';
  }

  @override
  String get dashboardProducers => 'Producteurs';

  @override
  String get dashboardContents => 'Contenus';

  @override
  String dashboardPublished(String count) {
    return '$count publiés';
  }

  @override
  String get dashboardViews => 'Vues totales';

  @override
  String get dashboardWatchTime => 'Temps de visionnage';

  @override
  String get dashboardSubscriptions => 'Abonnements actifs';

  @override
  String get dashboardRentals => 'Locations';

  @override
  String get dashboardRecentUsers => 'Derniers inscrits';

  @override
  String get dashboardRecentContents => 'Derniers contenus';

  @override
  String get dashboardNoUsers => 'Aucun inscrit pour le moment';

  @override
  String get dashboardNoContents => 'Aucun contenu pour le moment';

  @override
  String get dashboardSeeAll => 'Tout voir';

  @override
  String get dashboardPublicationRate => 'Taux de publication';

  @override
  String get dashboardActivationRate => 'Taux d\'activation';

  @override
  String get featuredSubtitle =>
      'Contenus mis en avant sur l\'accueil de l\'application';

  @override
  String get featuredNew => 'Mettre à la une';

  @override
  String get featuredEdit => 'Modifier la mise en avant';

  @override
  String get featuredEmpty => 'Aucune mise en avant';

  @override
  String get featuredCreated => 'Contenu mis à la une';

  @override
  String get featuredRemoved => 'Mise en avant retirée';

  @override
  String featuredRemoveTitle(String title) {
    return 'Retirer « $title » de la une ?';
  }

  @override
  String get featuredRemoveMessage =>
      'Le contenu reste publié, il n\'est simplement plus mis en avant.';

  @override
  String get featuredContent => 'Contenu';

  @override
  String get featuredContentHint => 'Contenus publiés ou programmés uniquement';

  @override
  String get featuredStartsAt => 'Début';

  @override
  String get featuredStartsAtHint => 'Laissez vide pour commencer maintenant';

  @override
  String get featuredEndsAt => 'Fin';

  @override
  String get featuredEndsAtHint => 'Laissez vide pour ne pas fixer de fin';

  @override
  String get featuredNoEnd => 'Sans fin';

  @override
  String get featuredInvalidPeriod => 'La fin doit être après le début';

  @override
  String get featuredPosition => 'Position';

  @override
  String get featuredPositionHint => '1 = premier affiché';

  @override
  String get featuredPinned => 'Épinglé';

  @override
  String get featuredPinnedHint => 'Imposé à tous les profils';

  @override
  String get featuredStateActive => 'En cours';

  @override
  String get featuredStateUpcoming => 'À venir';

  @override
  String get featuredStateExpired => 'Terminée';

  @override
  String get featuredFilterCurrent => 'En cours et à venir';

  @override
  String get plansSubtitle =>
      'Offres vendues aux utilisateurs, par durée et par zone';

  @override
  String get plansNew => 'Nouveau plan';

  @override
  String get plansEdit => 'Modifier le plan';

  @override
  String get plansEmpty => 'Aucun plan';

  @override
  String get plansCreated => 'Plan créé';

  @override
  String get plansPlan => 'Plan';

  @override
  String get plansType => 'Type';

  @override
  String get plansPrice => 'Prix';

  @override
  String get plansBenefits => 'Avantages';

  @override
  String get plansSubscribers => 'Abonnés';

  @override
  String plansTotalSubscriptions(int count) {
    return '$count abonnements au total';
  }

  @override
  String plansScreensCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count écrans',
      one: '$count écran',
    );
    return '$_temp0';
  }

  @override
  String get plansOfflineShort => 'hors ligne';

  @override
  String get plansAllZones => 'Toutes les zones';

  @override
  String get plansOnSale => 'En vente';

  @override
  String get plansOffSale => 'Retiré de la vente';

  @override
  String get plansOnSaleHint =>
      'Les abonnés actuels gardent leur accès si le plan est retiré';

  @override
  String get plansAutomatic => 'Automatique';

  @override
  String get plansTypeBasic => 'Basic';

  @override
  String get plansTypePremium => 'Premium';

  @override
  String get plansTypeTrial => 'Essai';

  @override
  String get plansInterval => 'Durée';

  @override
  String get plansIntervalDaily => '1 jour';

  @override
  String get plansIntervalWeekly => '1 semaine';

  @override
  String get plansIntervalMonthly => '1 mois';

  @override
  String get plansIntervalQuarterly => '3 mois';

  @override
  String get plansIntervalSemiannually => '6 mois';

  @override
  String get plansIntervalAnnually => '1 an';

  @override
  String get plansDescription => 'Description';

  @override
  String get plansQuality => 'Qualité maximale';

  @override
  String get plansMaxProfiles => 'Nombre de profils';

  @override
  String get plansMaxScreens => 'Écrans simultanés';

  @override
  String get plansCountInvalid => 'Entre 1 et 10';

  @override
  String get plansOffline => 'Téléchargement hors connexion';

  @override
  String get plansPriceHint => 'S\'applique aux nouveaux achats uniquement';

  @override
  String get plansUniqueHint => 'Un seul plan en vente par type, durée et zone';

  @override
  String get plansLockedHint =>
      'Plan déjà souscrit : type, durée et zone ne peuvent plus changer';

  @override
  String get plansTrialHint =>
      'Plan d\'essai attribué automatiquement : son offre et son prix sont fixes';

  @override
  String plansForeignCurrency(String currency) {
    return 'Prix en $currency, facturé à tort comme des XOF. Retirez ce plan de la vente et créez-en un en XOF';
  }

  @override
  String plansDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get plansDeleteMessage =>
      'Ce plan n\'a jamais eu d\'abonné : il sera supprimé définitivement.';

  @override
  String get plansWithdrawMessage =>
      'Ce plan a déjà été souscrit : il sera seulement retiré de la vente, sans effet sur ses abonnés.';

  @override
  String get plansWithdraw => 'Retirer de la vente';

  @override
  String get plansWithdrawn => 'Plan retiré de la vente';

  @override
  String get producersTitle => 'Producteurs';

  @override
  String get producersSubtitle =>
      'Maisons de production, vérification et équipes';

  @override
  String get producersAdd => 'Nouveau producteur';

  @override
  String get producersSearchHint => 'Rechercher par nom…';

  @override
  String get producersColumnProducer => 'Producteur';

  @override
  String get producersColumnVerified => 'Vérification';

  @override
  String get producersVerified => 'Vérifié';

  @override
  String get producersNotVerified => 'Non vérifié';

  @override
  String get producersVerify => 'Vérifier';

  @override
  String get producersUnverify => 'Retirer la vérification';

  @override
  String get producersVerifiedSuccess => 'Producteur vérifié';

  @override
  String get producersUnverifiedSuccess => 'Vérification retirée';

  @override
  String get producersEmpty => 'Aucun producteur trouvé';

  @override
  String get producersCreateTitle => 'Nouveau producteur';

  @override
  String producersEditTitle(String name) {
    return 'Modifier $name';
  }

  @override
  String get producersOriginCountry => 'Pays d\'origine';

  @override
  String get producersContact => 'Contact';

  @override
  String get producersCreated => 'Producteur créé';

  @override
  String get producersUpdated => 'Producteur modifié';

  @override
  String get producersSlug => 'Slug';

  @override
  String get producersContents => 'Contenus';

  @override
  String producersTeam(int count) {
    return 'Équipe ($count)';
  }

  @override
  String get producersNoMembers => 'Aucun membre dans l\'équipe';

  @override
  String get producersAddMember => 'Ajouter un membre';

  @override
  String get producersMemberLastName => 'Nom';

  @override
  String get producersMemberFirstName => 'Prénoms';

  @override
  String get producersMemberAdded => 'Invitation envoyée';

  @override
  String get producersMemberRemoved => 'Membre retiré';

  @override
  String get producersRemoveMember => 'Retirer le membre';

  @override
  String get producersRemoveMemberTitle => 'Retirer ce membre ?';

  @override
  String producersRemoveMemberMessage(String name) {
    return '$name sera retiré de l\'équipe du producteur.';
  }

  @override
  String get producersOwnerHint =>
      'Le propriétaire est désigné via un accès dédié et remplace le propriétaire actuel.';

  @override
  String get producersRoleOwner => 'Propriétaire';

  @override
  String get producersRoleManager => 'Manager';

  @override
  String get producersRoleAccountant => 'Comptable';

  @override
  String get producersRoleViewer => 'Lecteur';

  @override
  String get producersLogoUrl => 'URL du logo';

  @override
  String get producersInviteLinkTitle => 'Email non envoyé';

  @override
  String producersInviteLinkMessage(String email) {
    return 'L\'invitation est créée, mais l\'email n\'est pas parti. Transmettez ce lien à $email : il ne sera plus affiché.';
  }

  @override
  String get producersInviteLinkCopy => 'Copier le lien';

  @override
  String get producersInviteLinkCopied => 'Lien copié';

  @override
  String get revenuesTitle => 'Revenus';

  @override
  String get revenuesSubtitle =>
      'Chiffre d\'affaires, répartition et reversements aux producteurs';

  @override
  String get revenuesTabOverview => 'Vue d\'ensemble';

  @override
  String get revenuesTabProducers => 'Producteurs';

  @override
  String get revenuesTabPayouts => 'Reversements';

  @override
  String get revenuesTotalGross => 'Chiffre d\'affaires';

  @override
  String get revenuesProducerShare => 'Part producteurs';

  @override
  String get revenuesPlatformShare => 'Part plateforme';

  @override
  String get revenuesPendingPayouts => 'Reversements en attente';

  @override
  String revenuesPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reversements',
      one: '1 reversement',
      zero: 'Aucun reversement',
    );
    return '$_temp0';
  }

  @override
  String get revenuesMonthlyTitle => 'Évolution mensuelle';

  @override
  String get revenuesMonthlySubtitle => 'Revenus bruts par source';

  @override
  String get revenuesBySourceTitle => 'Répartition par source';

  @override
  String get revenuesNoData => 'Aucune donnée de revenus pour le moment';

  @override
  String get revenuesSourceSubscription => 'Abonnements';

  @override
  String get revenuesSourceRental => 'Locations';

  @override
  String get revenuesSourceAdvertising => 'Publicité';

  @override
  String get revenuesProducersTitle => 'Revenus par producteur';

  @override
  String get revenuesNoProducers => 'Aucun revenu producteur';

  @override
  String get revenuesColProducer => 'Producteur';

  @override
  String get revenuesColGross => 'CA brut';

  @override
  String get revenuesColProducerShare => 'Part producteur';

  @override
  String get revenuesColPlatformShare => 'Part plateforme';

  @override
  String get revenuesColSource => 'Source';

  @override
  String get revenuesColPeriod => 'Période';

  @override
  String get revenuesColAmount => 'Montant';

  @override
  String get revenuesNoPayouts =>
      'Aucun reversement ne correspond à ces filtres';

  @override
  String get revenuesFilterStatus => 'Statut';

  @override
  String get revenuesFilterProducer => 'Producteur';

  @override
  String get revenuesStatusPending => 'En attente';

  @override
  String get revenuesStatusCalculated => 'Calculé';

  @override
  String get revenuesStatusApproved => 'Approuvé';

  @override
  String get revenuesStatusPaid => 'Payé';

  @override
  String get revenuesStatusDisputed => 'Contesté';

  @override
  String get revenuesActionApprove => 'Approuver';

  @override
  String get revenuesActionDispute => 'Contester';

  @override
  String get revenuesActionDetails => 'Voir le détail';

  @override
  String get revenuesApproveTitle => 'Approuver ce reversement ?';

  @override
  String revenuesApproveMessage(String amount, String producer) {
    return 'Le reversement de $amount à $producer sera validé pour paiement.';
  }

  @override
  String get revenuesDisputeTitle => 'Contester ce reversement ?';

  @override
  String get revenuesDisputeMessage =>
      'Le reversement sera bloqué jusqu\'à résolution du litige.';

  @override
  String get revenuesPaymentRef => 'Référence du virement';

  @override
  String get revenuesApproved => 'Reversement approuvé';

  @override
  String get revenuesDisputed => 'Reversement contesté';

  @override
  String revenuesPayoutTitle(String producer) {
    return 'Reversement — $producer';
  }

  @override
  String get revenuesGross => 'CA brut';

  @override
  String get revenuesPlatformPart => 'Part plateforme';

  @override
  String get revenuesProducerPart => 'Part producteur';

  @override
  String get revenuesWatchMinutes => 'Minutes visionnées';

  @override
  String get revenuesRentals => 'Locations';

  @override
  String get revenuesPaidAt => 'Payé le';

  @override
  String revenuesDetailsByContent(int count) {
    return 'Détail par contenu ($count)';
  }

  @override
  String revenuesDetailMinutes(String value) {
    return '$value min';
  }

  @override
  String revenuesDetailRentals(int count) {
    return '$count locations';
  }

  @override
  String revenuesDetailAds(int count) {
    return '$count impressions pub';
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
    return 'dont $amount estimés';
  }

  @override
  String get revenuesMonthsTitle => 'Mois par mois';

  @override
  String get revenuesMonthsSubtitle =>
      'Un mois terminé doit être figé pour que les producteurs puissent retirer leur part';

  @override
  String get revenuesColMonth => 'Mois';

  @override
  String get revenuesEstimated => 'Estimé';

  @override
  String get revenuesFinalized => 'Figé';

  @override
  String revenuesMonthDetails(String month) {
    return 'Revenus de $month';
  }

  @override
  String get revenuesMonthUnallocated => 'Abonnements non attribués';

  @override
  String get revenuesMonthUnallocatedHint =>
      'Aucune minute vue par des abonnés : ce montant reste à la plateforme';

  @override
  String get revenuesMonthLines => 'Par producteur';

  @override
  String get revenuesMonthNoLines => 'Aucune part producteur ce mois-ci';

  @override
  String get revenuesMonthFinalizedHint =>
      'Calcul actuel. Les montants figés sont dans l\'onglet Reversements.';

  @override
  String get revenuesFinalize => 'Figer ce mois';

  @override
  String get revenuesRecompute => 'Recalculer ce mois';

  @override
  String revenuesFinalizeTitle(String month) {
    return 'Figer $month ?';
  }

  @override
  String revenuesFinalizeSummary(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reversements seront créés',
      one: '1 reversement sera créé',
      zero: 'Aucun reversement ne sera créé',
    );
    return '$_temp0, pour un total de $amount.';
  }

  @override
  String revenuesFinalizeKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count reversements déjà approuvés, payés ou contestés ne changent pas.',
      one: '1 reversement déjà approuvé, payé ou contesté ne change pas.',
    );
    return '$_temp0';
  }

  @override
  String revenuesFinalizeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anciens reversements seront supprimés.',
      one: '1 ancien reversement sera supprimé.',
    );
    return '$_temp0';
  }

  @override
  String get revenuesFinalizeEffect =>
      'Ces montants deviennent retirables par les producteurs.';

  @override
  String get revenuesFinalizeDone => 'Reversements calculés';

  @override
  String get revenuesColEstimated => 'Dont estimé';

  @override
  String get revenuesColSharePct => 'Taux plateforme';

  @override
  String get revenuesShareEdit => 'Modifier le taux plateforme';

  @override
  String get revenuesShareHint => 'S\'applique aux mois pas encore figés';

  @override
  String get revenuesShareLabel => 'Part gardée par la plateforme (%)';

  @override
  String get revenuesShareInvalid => 'Nombre entre 0 et 100';

  @override
  String get teamTitle => 'Équipe admin';

  @override
  String get teamSubtitle => 'Gérez les accès au tableau de bord';

  @override
  String get teamTabMembers => 'Membres';

  @override
  String get teamTabInvitations => 'Invitations';

  @override
  String get teamInvite => 'Inviter un membre';

  @override
  String get teamSearchHint => 'Rechercher un membre…';

  @override
  String get teamNoMembers => 'Aucun membre trouvé';

  @override
  String get teamNoInvitations => 'Aucune invitation en attente';

  @override
  String get teamColMember => 'Membre';

  @override
  String get teamColLastLogin => 'Dernière connexion';

  @override
  String get teamNever => 'Jamais';

  @override
  String get teamChangeRole => 'Changer le rôle';

  @override
  String get teamDeactivate => 'Désactiver';

  @override
  String get teamReactivate => 'Réactiver';

  @override
  String get teamRemove => 'Retirer';

  @override
  String get teamRemoveTitle => 'Retirer ce membre ?';

  @override
  String teamRemoveMessage(String name) {
    return '$name perdra l\'accès au tableau de bord admin.';
  }

  @override
  String get teamDeactivateTitle => 'Désactiver ce membre ?';

  @override
  String teamDeactivateMessage(String name) {
    return '$name ne pourra plus se connecter tant qu\'il n\'est pas réactivé.';
  }

  @override
  String get teamRoleUpdated => 'Rôle mis à jour';

  @override
  String get teamMemberUpdated => 'Membre mis à jour';

  @override
  String get teamMemberRemoved => 'Membre retiré';

  @override
  String get teamInviteTitle => 'Inviter un membre';

  @override
  String get teamInviteSubtitle => 'Un email d\'invitation sera envoyé';

  @override
  String get teamInviteSend => 'Envoyer l\'invitation';

  @override
  String get teamInviteSent => 'Invitation envoyée';

  @override
  String get teamCancelInvitation => 'Annuler l\'invitation';

  @override
  String get teamCancelInvitationTitle => 'Annuler cette invitation ?';

  @override
  String teamCancelInvitationMessage(String email) {
    return '$email ne pourra plus utiliser ce lien.';
  }

  @override
  String get teamInvitationCancelled => 'Invitation annulée';

  @override
  String get teamInvitationExpired => 'Expirée';

  @override
  String teamInvitationExpires(String date) {
    return 'Expire le $date';
  }

  @override
  String teamInvitedBy(String name) {
    return 'Invité par $name';
  }

  @override
  String get usersTitle => 'Utilisateurs';

  @override
  String get usersSubtitle =>
      'Gérez les comptes abonnés, leurs essais et leurs accès';

  @override
  String get usersSearchHint => 'Rechercher par nom ou email…';

  @override
  String get usersColumnUser => 'Utilisateur';

  @override
  String get usersColumnTrial => 'Essai';

  @override
  String get usersColumnSignedUp => 'Inscrit le';

  @override
  String get usersFilterStatus => 'Statut';

  @override
  String get usersFilterTrial => 'Essai';

  @override
  String get usersEmpty => 'Aucun utilisateur trouvé';

  @override
  String get usersNoName => 'Sans nom';

  @override
  String get usersActionDetails => 'Voir le détail';

  @override
  String get usersActionActivate => 'Activer';

  @override
  String get usersActionDeactivate => 'Désactiver';

  @override
  String get usersActionExtendTrial => 'Prolonger l\'essai';

  @override
  String usersActivateTitle(String name) {
    return 'Activer $name ?';
  }

  @override
  String usersDeactivateTitle(String name) {
    return 'Désactiver $name ?';
  }

  @override
  String get usersActivateMessage =>
      'L\'utilisateur pourra à nouveau se connecter.';

  @override
  String get usersDeactivateMessage =>
      'L\'utilisateur ne pourra plus se connecter tant que son compte est désactivé.';

  @override
  String get usersActivated => 'Utilisateur activé';

  @override
  String get usersDeactivated => 'Utilisateur désactivé';

  @override
  String get usersExtendTrialTitle => 'Prolonger l\'essai';

  @override
  String usersExtendTrialFor(String name) {
    return 'Pour $name';
  }

  @override
  String get usersExtendTrialDays => 'Nombre de jours';

  @override
  String get usersExtendTrialDaysError => 'Saisissez un nombre entre 1 et 365';

  @override
  String get usersExtendTrialSubmit => 'Prolonger';

  @override
  String usersTrialExtended(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Essai prolongé de $days jours',
      one: 'Essai prolongé d\'1 jour',
    );
    return '$_temp0';
  }

  @override
  String get usersId => 'Identifiant';

  @override
  String get usersEmailVerified => 'Email vérifié';

  @override
  String get usersTrialEnd => 'Fin de l\'essai';

  @override
  String get usersSignedUpAt => 'Inscrit le';

  @override
  String get usersLastSignIn => 'Dernière connexion';

  @override
  String get usersPayments => 'Paiements';

  @override
  String get usersSubscription => 'Abonnement';

  @override
  String usersSubscriptionExpires(String date) {
    return 'Expire le $date';
  }

  @override
  String usersProfiles(int count) {
    return 'Profils ($count)';
  }

  @override
  String get usersProfilePrimary => 'Principal';

  @override
  String get usersProfileChild => 'Enfant';

  @override
  String get usersNoSubscription => 'Aucun abonnement actif';

  @override
  String get withdrawalsSubtitle =>
      'Demandes des producteurs et transferts Mobile Money';

  @override
  String get withdrawalsEmpty => 'Aucun retrait ne correspond à ces filtres';

  @override
  String get withdrawalsProducer => 'Producteur';

  @override
  String get withdrawalsAmountLabel => 'Montant';

  @override
  String withdrawalsAmount(String currency) {
    return 'Montant ($currency)';
  }

  @override
  String withdrawalsAmountRange(String min, String max) {
    return 'Entre $min et $max';
  }

  @override
  String get withdrawalsAmountInvalid =>
      'Montant entier, entre le minimum et le solde disponible';

  @override
  String get withdrawalsAccount => 'Compte de réception';

  @override
  String get withdrawalsAccountHint => 'Compte Mobile Money du producteur';

  @override
  String get withdrawalsEditAccount => 'Modifier le compte de réception';

  @override
  String get withdrawalsNoAccount => 'Non renseigné';

  @override
  String get withdrawalsAccountRequired =>
      'Renseignez le compte de réception du producteur avant de lui verser de l\'argent.';

  @override
  String withdrawalsTooLow(String min) {
    return 'Solde disponible insuffisant : le minimum est de $min. Seuls les mois figés sont retirables.';
  }

  @override
  String get withdrawalsMethod => 'Opérateur';

  @override
  String get withdrawalsPhoneInvalid =>
      'Format international attendu, ex. +2250700000101';

  @override
  String get withdrawalsHolder => 'Nom du titulaire (optionnel)';

  @override
  String get withdrawalsHolderInvalid => '2 caractères minimum';

  @override
  String get withdrawalsAvailable => 'Disponible';

  @override
  String get withdrawalsCredited => 'Parts des mois figés';

  @override
  String get withdrawalsReserved => 'Retraits en cours';

  @override
  String get withdrawalsWithdrawn => 'Déjà versé';

  @override
  String get withdrawalsDirect => 'Reversement direct';

  @override
  String get withdrawalsDirectHint =>
      'Sans demande du producteur : l\'argent part aussitôt';

  @override
  String get withdrawalsNoteOptional => 'Note (optionnel)';

  @override
  String get withdrawalsNote => 'Note';

  @override
  String get withdrawalsSendTitle => 'Envoyer l\'argent ?';

  @override
  String withdrawalsSendMessage(
    String amount,
    String name,
    String method,
    String phone,
  ) {
    return '$amount seront envoyés à $name sur $method $phone. Un transfert parti ne peut plus être annulé.';
  }

  @override
  String get withdrawalsSendNow => 'Envoyer';

  @override
  String get withdrawalsTheProducer => 'ce producteur';

  @override
  String get withdrawalsApproveTitle => 'Valider et envoyer l\'argent ?';

  @override
  String get withdrawalsResendTitle => 'Relancer le transfert ?';

  @override
  String get withdrawalsApprove => 'Valider et envoyer';

  @override
  String get withdrawalsResend => 'Relancer l\'envoi';

  @override
  String get withdrawalsReject => 'Refuser';

  @override
  String get withdrawalsRefresh => 'Relever l\'état';

  @override
  String get withdrawalsResolve => 'Résoudre manuellement';

  @override
  String get withdrawalsCancel => 'Annuler le retrait';

  @override
  String get withdrawalsSent =>
      'Transfert envoyé, en attente de confirmation de l\'opérateur';

  @override
  String get withdrawalsReceived => 'Transfert reçu par le producteur';

  @override
  String withdrawalsSendFailed(String reason) {
    return 'Le transfert n\'a pas abouti : $reason';
  }

  @override
  String get withdrawalsRejected => 'Demande refusée';

  @override
  String get withdrawalsCancelled => 'Retrait annulé, montant rendu au solde';

  @override
  String get withdrawalsResolved => 'Retrait résolu';

  @override
  String get withdrawalsUncertain =>
      'L\'issue du dernier envoi est inconnue : l\'argent est peut-être parti. Vérifiez chez le fournisseur, puis résolvez manuellement.';

  @override
  String get withdrawalsUnknownTitle => 'Réponse du serveur non reçue';

  @override
  String get withdrawalsUnknownMessage =>
      'Le reversement a peut-être été créé et envoyé. Vérifiez la liste des retraits avant de recommencer, sinon le producteur pourrait être payé deux fois.';

  @override
  String get withdrawalsCancelTitle => 'Annuler ce retrait ?';

  @override
  String get withdrawalsCancelMessage =>
      'Le montant sera rendu au solde du producteur.';

  @override
  String get withdrawalsRejectTitle => 'Refuser la demande';

  @override
  String get withdrawalsRejectHint =>
      'Le montant est rendu au solde du producteur';

  @override
  String get withdrawalsReason => 'Motif du refus';

  @override
  String get withdrawalsTextTooShort => '3 caractères minimum';

  @override
  String get withdrawalsResolveHint =>
      'Après vérification chez le fournisseur de paiement';

  @override
  String get withdrawalsOutcome => 'Résultat constaté';

  @override
  String get withdrawalsOutcomeSucceeded => 'L\'argent a été reçu';

  @override
  String get withdrawalsOutcomeFailed => 'L\'argent n\'est pas parti';

  @override
  String get withdrawalsOutcomeFailedHint =>
      'Le montant redeviendra disponible : si l\'argent était en fait parti, le producteur pourrait être payé deux fois.';

  @override
  String get withdrawalsComment => 'Ce qui a été vérifié';

  @override
  String get withdrawalsReferenceOptional => 'Référence opérateur (optionnel)';

  @override
  String get withdrawalsReference => 'Référence opérateur';

  @override
  String withdrawalsDetailsTitle(String producer) {
    return 'Retrait — $producer';
  }

  @override
  String get withdrawalsFee => 'Frais (plateforme)';

  @override
  String get withdrawalsOrigin => 'Origine';

  @override
  String get withdrawalsByAdmin => 'Reversement direct';

  @override
  String get withdrawalsByProducer => 'Demande du producteur';

  @override
  String get withdrawalsRequestedAt => 'Créé le';

  @override
  String get withdrawalsReviewedAt => 'Traité le';

  @override
  String get withdrawalsSentAt => 'Envoyé le';

  @override
  String get withdrawalsCompletedAt => 'Terminé le';

  @override
  String get withdrawalsProvider => 'Fournisseur';

  @override
  String get withdrawalsLastMessage => 'Dernier message';

  @override
  String withdrawalsProviderBalance(String provider, String balance) {
    return 'Solde du compte de transferts ($provider) : $balance';
  }

  @override
  String withdrawalsProviderUnavailable(String reason) {
    return 'Solde du compte de transferts indisponible : $reason';
  }

  @override
  String get withdrawalsStatusRequested => 'À valider';

  @override
  String get withdrawalsStatusApproved => 'À envoyer';

  @override
  String get withdrawalsStatusProcessing => 'En cours';

  @override
  String get withdrawalsStatusSucceeded => 'Versé';

  @override
  String get withdrawalsStatusFailed => 'Échoué';

  @override
  String get withdrawalsStatusRejected => 'Refusé';

  @override
  String get withdrawalsStatusCancelled => 'Annulé';
}
