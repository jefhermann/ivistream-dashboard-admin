import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @adsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Publicités vidéo diffusées aux utilisateurs en période d\'essai'**
  String get adsSubtitle;

  /// No description provided for @adsNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle campagne'**
  String get adsNew;

  /// No description provided for @adsEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la campagne'**
  String get adsEdit;

  /// No description provided for @adsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune campagne'**
  String get adsEmpty;

  /// No description provided for @adsCreated.
  ///
  /// In fr, this message translates to:
  /// **'Campagne créée'**
  String get adsCreated;

  /// No description provided for @adsDeactivated.
  ///
  /// In fr, this message translates to:
  /// **'Campagne désactivée : elle a déjà été diffusée, ses statistiques sont conservées'**
  String get adsDeactivated;

  /// No description provided for @adsDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {title} » ?'**
  String adsDeleteTitle(String title);

  /// No description provided for @adsDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Si elle a déjà été diffusée, elle sera seulement désactivée.'**
  String get adsDeleteMessage;

  /// No description provided for @adsCampaign.
  ///
  /// In fr, this message translates to:
  /// **'Campagne'**
  String get adsCampaign;

  /// No description provided for @adsActive.
  ///
  /// In fr, this message translates to:
  /// **'Actives'**
  String get adsActive;

  /// No description provided for @adsInactive.
  ///
  /// In fr, this message translates to:
  /// **'Inactives'**
  String get adsInactive;

  /// No description provided for @adsLive.
  ///
  /// In fr, this message translates to:
  /// **'En diffusion'**
  String get adsLive;

  /// No description provided for @adsOutOfPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Hors période'**
  String get adsOutOfPeriod;

  /// No description provided for @adsAllCountries.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get adsAllCountries;

  /// No description provided for @adsEndsAt.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get adsEndsAt;

  /// No description provided for @adsNoLimit.
  ///
  /// In fr, this message translates to:
  /// **'Sans fin'**
  String get adsNoLimit;

  /// No description provided for @adsImpressions.
  ///
  /// In fr, this message translates to:
  /// **'Impressions'**
  String get adsImpressions;

  /// No description provided for @adsSkipped.
  ///
  /// In fr, this message translates to:
  /// **'{count} passées'**
  String adsSkipped(int count);

  /// No description provided for @adsRevenue.
  ///
  /// In fr, this message translates to:
  /// **'Revenu estimé'**
  String get adsRevenue;

  /// No description provided for @adsAdvertiser.
  ///
  /// In fr, this message translates to:
  /// **'Annonceur'**
  String get adsAdvertiser;

  /// No description provided for @adsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get adsTitle;

  /// No description provided for @adsVideoUrl.
  ///
  /// In fr, this message translates to:
  /// **'URL de la vidéo'**
  String get adsVideoUrl;

  /// No description provided for @adsVideoUrlHint.
  ///
  /// In fr, this message translates to:
  /// **'Lien HLS ou MP4'**
  String get adsVideoUrlHint;

  /// No description provided for @adsDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée (secondes)'**
  String get adsDuration;

  /// No description provided for @adsDurationHint.
  ///
  /// In fr, this message translates to:
  /// **'De 1 à 300'**
  String get adsDurationHint;

  /// No description provided for @adsSkippableAfter.
  ///
  /// In fr, this message translates to:
  /// **'Passable après (secondes)'**
  String get adsSkippableAfter;

  /// No description provided for @adsSkippableAfterHint.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour empêcher de passer la publicité'**
  String get adsSkippableAfterHint;

  /// No description provided for @adsSkippableInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Doit être inférieur à la durée'**
  String get adsSkippableInvalid;

  /// No description provided for @adsClickUrl.
  ///
  /// In fr, this message translates to:
  /// **'Lien « En savoir plus »'**
  String get adsClickUrl;

  /// No description provided for @adsTargetCountries.
  ///
  /// In fr, this message translates to:
  /// **'Pays ciblés'**
  String get adsTargetCountries;

  /// No description provided for @adsTargetCountriesHint.
  ///
  /// In fr, this message translates to:
  /// **'Aucun pays choisi = diffusée partout'**
  String get adsTargetCountriesHint;

  /// No description provided for @adsCpm.
  ///
  /// In fr, this message translates to:
  /// **'CPM'**
  String get adsCpm;

  /// No description provided for @adsCpmHint.
  ///
  /// In fr, this message translates to:
  /// **'Revenu pour 1000 impressions'**
  String get adsCpmHint;

  /// No description provided for @adsWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get adsWeight;

  /// No description provided for @adsWeightHint.
  ///
  /// In fr, this message translates to:
  /// **'De 1 à 100 ; 2 = diffusée deux fois plus souvent que 1'**
  String get adsWeightHint;

  /// No description provided for @genresTitle.
  ///
  /// In fr, this message translates to:
  /// **'Genres'**
  String get genresTitle;

  /// No description provided for @genresSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun genre} =1{1 genre au total} other{{count} genres au total}}'**
  String genresSubtitle(int count);

  /// No description provided for @genresNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau genre'**
  String get genresNew;

  /// No description provided for @genresSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un genre…'**
  String get genresSearch;

  /// No description provided for @genresEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun genre trouvé'**
  String get genresEmpty;

  /// No description provided for @genresCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un genre'**
  String get genresCreateTitle;

  /// No description provided for @genresEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier « {name} »'**
  String genresEditTitle(String name);

  /// No description provided for @genresSlug.
  ///
  /// In fr, this message translates to:
  /// **'Slug'**
  String get genresSlug;

  /// No description provided for @genresCreated.
  ///
  /// In fr, this message translates to:
  /// **'Genre créé'**
  String get genresCreated;

  /// No description provided for @genresUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Genre mis à jour'**
  String get genresUpdated;

  /// No description provided for @genresActivate.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get genresActivate;

  /// No description provided for @genresDeactivate.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get genresDeactivate;

  /// No description provided for @personsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Personnes'**
  String get personsTitle;

  /// No description provided for @personsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune personne} =1{1 personne au total} other{{count} personnes au total}}'**
  String personsSubtitle(int count);

  /// No description provided for @personsNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle personne'**
  String get personsNew;

  /// No description provided for @personsSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une personne…'**
  String get personsSearch;

  /// No description provided for @personsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune personne trouvée'**
  String get personsEmpty;

  /// No description provided for @personsCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle personne'**
  String get personsCreateTitle;

  /// No description provided for @personsEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier « {name} »'**
  String personsEditTitle(String name);

  /// No description provided for @personsBio.
  ///
  /// In fr, this message translates to:
  /// **'Biographie'**
  String get personsBio;

  /// No description provided for @personsCreated.
  ///
  /// In fr, this message translates to:
  /// **'Personne créée'**
  String get personsCreated;

  /// No description provided for @personsUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Personne mise à jour'**
  String get personsUpdated;

  /// No description provided for @personsRoleDirector.
  ///
  /// In fr, this message translates to:
  /// **'Réalisateur'**
  String get personsRoleDirector;

  /// No description provided for @personsRoleActor.
  ///
  /// In fr, this message translates to:
  /// **'Acteur'**
  String get personsRoleActor;

  /// No description provided for @personsInvalidUrl.
  ///
  /// In fr, this message translates to:
  /// **'URL invalide'**
  String get personsInvalidUrl;

  /// No description provided for @countriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get countriesTitle;

  /// No description provided for @countriesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun pays} =1{1 pays au total} other{{count} pays au total}}'**
  String countriesSubtitle(int count);

  /// No description provided for @countriesNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau pays'**
  String get countriesNew;

  /// No description provided for @countriesSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un pays…'**
  String get countriesSearch;

  /// No description provided for @countriesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun pays trouvé'**
  String get countriesEmpty;

  /// No description provided for @countriesCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un pays'**
  String get countriesCreateTitle;

  /// No description provided for @countriesEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier « {name} »'**
  String countriesEditTitle(String name);

  /// No description provided for @countriesCode.
  ///
  /// In fr, this message translates to:
  /// **'Code ISO'**
  String get countriesCode;

  /// No description provided for @countriesCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. CI, FR'**
  String get countriesCodeHint;

  /// No description provided for @countriesCodeInvalid.
  ///
  /// In fr, this message translates to:
  /// **'2 lettres attendues (ISO 3166-1)'**
  String get countriesCodeInvalid;

  /// No description provided for @countriesZone.
  ///
  /// In fr, this message translates to:
  /// **'Zone'**
  String get countriesZone;

  /// No description provided for @countriesZoneAfrica.
  ///
  /// In fr, this message translates to:
  /// **'Afrique'**
  String get countriesZoneAfrica;

  /// No description provided for @countriesZoneInternational.
  ///
  /// In fr, this message translates to:
  /// **'International'**
  String get countriesZoneInternational;

  /// No description provided for @countriesCreated.
  ///
  /// In fr, this message translates to:
  /// **'Pays créé'**
  String get countriesCreated;

  /// No description provided for @countriesUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Pays mis à jour'**
  String get countriesUpdated;

  /// No description provided for @catalogDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {name} » ?'**
  String catalogDeleteTitle(String name);

  /// No description provided for @genresDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le genre sera retiré définitivement.'**
  String get genresDeleteMessage;

  /// No description provided for @personsDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'La personne, sa photo et ses liens avec les contenus seront supprimés définitivement.'**
  String get personsDeleteMessage;

  /// No description provided for @countriesDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Suppression définitive. Impossible si le pays est utilisé par un contenu ou un producteur.'**
  String get countriesDeleteMessage;

  /// No description provided for @personsPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get personsPhoto;

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'IviStream Admin'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In fr, this message translates to:
  /// **'Espace administration'**
  String get appTagline;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonConfirm;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get commonAdd;

  /// No description provided for @commonCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get commonCreate;

  /// No description provided for @commonUpdate.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour'**
  String get commonUpdate;

  /// No description provided for @commonClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// No description provided for @commonSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher…'**
  String get commonSearch;

  /// No description provided for @commonActions.
  ///
  /// In fr, this message translates to:
  /// **'Actions'**
  String get commonActions;

  /// No description provided for @commonStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get commonStatus;

  /// No description provided for @commonActive.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get commonActive;

  /// No description provided for @commonInactive.
  ///
  /// In fr, this message translates to:
  /// **'Inactif'**
  String get commonInactive;

  /// No description provided for @commonAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get commonAll;

  /// No description provided for @commonYes.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get commonNo;

  /// No description provided for @commonName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get commonName;

  /// No description provided for @commonEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get commonEmail;

  /// No description provided for @commonPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get commonPhone;

  /// No description provided for @commonDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get commonDescription;

  /// No description provided for @commonCountry.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get commonCountry;

  /// No description provided for @commonRole.
  ///
  /// In fr, this message translates to:
  /// **'Rôle'**
  String get commonRole;

  /// No description provided for @commonCreatedAt.
  ///
  /// In fr, this message translates to:
  /// **'Créé le'**
  String get commonCreatedAt;

  /// No description provided for @commonDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails'**
  String get commonDetails;

  /// No description provided for @commonRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get commonRefresh;

  /// No description provided for @commonFilters.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get commonFilters;

  /// No description provided for @commonClearFilters.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get commonClearFilters;

  /// No description provided for @commonNoData.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée'**
  String get commonNoData;

  /// No description provided for @commonNoResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat ne correspond à votre recherche'**
  String get commonNoResults;

  /// No description provided for @commonLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get commonLoading;

  /// No description provided for @commonUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Inconnu'**
  String get commonUnknown;

  /// No description provided for @commonNotAvailable.
  ///
  /// In fr, this message translates to:
  /// **'N/A'**
  String get commonNotAvailable;

  /// No description provided for @commonSaved.
  ///
  /// In fr, this message translates to:
  /// **'Modifications enregistrées'**
  String get commonSaved;

  /// No description provided for @commonCreated.
  ///
  /// In fr, this message translates to:
  /// **'Élément créé avec succès'**
  String get commonCreated;

  /// No description provided for @commonDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Élément supprimé'**
  String get commonDeleted;

  /// No description provided for @commonOperationFailed.
  ///
  /// In fr, this message translates to:
  /// **'L\'opération a échoué'**
  String get commonOperationFailed;

  /// No description provided for @commonRequiredField.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get commonRequiredField;

  /// No description provided for @commonInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide'**
  String get commonInvalidEmail;

  /// No description provided for @commonInvalidNumber.
  ///
  /// In fr, this message translates to:
  /// **'Nombre invalide'**
  String get commonInvalidNumber;

  /// No description provided for @commonPageOf.
  ///
  /// In fr, this message translates to:
  /// **'Page {page} sur {total}'**
  String commonPageOf(int page, int total);

  /// No description provided for @commonTotalItems.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun élément} =1{1 élément} other{{count} éléments}}'**
  String commonTotalItems(int count);

  /// No description provided for @commonPickImage.
  ///
  /// In fr, this message translates to:
  /// **'Cliquez pour ajouter une image'**
  String get commonPickImage;

  /// No description provided for @commonRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get commonRemove;

  /// No description provided for @commonImageLoadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger cette image'**
  String get commonImageLoadFailed;

  /// No description provided for @commonSelectAtLeastOne.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez sélectionner au moins un élément'**
  String get commonSelectAtLeastOne;

  /// No description provided for @commonSearchIn.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher dans {label}…'**
  String commonSearchIn(String label);

  /// No description provided for @navDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get navDashboard;

  /// No description provided for @navUsers.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get navUsers;

  /// No description provided for @navContents.
  ///
  /// In fr, this message translates to:
  /// **'Contenus'**
  String get navContents;

  /// No description provided for @navGenres.
  ///
  /// In fr, this message translates to:
  /// **'Genres'**
  String get navGenres;

  /// No description provided for @navProducers.
  ///
  /// In fr, this message translates to:
  /// **'Producteurs'**
  String get navProducers;

  /// No description provided for @navPersons.
  ///
  /// In fr, this message translates to:
  /// **'Personnes'**
  String get navPersons;

  /// No description provided for @navCountries.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get navCountries;

  /// No description provided for @navRevenues.
  ///
  /// In fr, this message translates to:
  /// **'Revenus'**
  String get navRevenues;

  /// No description provided for @navTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe admin'**
  String get navTeam;

  /// No description provided for @navSectionCatalog.
  ///
  /// In fr, this message translates to:
  /// **'Catalogue'**
  String get navSectionCatalog;

  /// No description provided for @navSectionCommunity.
  ///
  /// In fr, this message translates to:
  /// **'Communauté'**
  String get navSectionCommunity;

  /// No description provided for @navSectionFinance.
  ///
  /// In fr, this message translates to:
  /// **'Finance'**
  String get navSectionFinance;

  /// No description provided for @navSectionAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Administration'**
  String get navSectionAdmin;

  /// No description provided for @navCollapse.
  ///
  /// In fr, this message translates to:
  /// **'Réduire le menu'**
  String get navCollapse;

  /// No description provided for @navExpand.
  ///
  /// In fr, this message translates to:
  /// **'Déplier le menu'**
  String get navExpand;

  /// No description provided for @authTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get authTitle;

  /// No description provided for @authSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous à l\'espace d\'administration IviStream'**
  String get authSubtitle;

  /// No description provided for @authEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get authPassword;

  /// No description provided for @authSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authSignIn;

  /// No description provided for @authSignOut.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get authSignOut;

  /// No description provided for @authSignOutConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get authSignOutConfirmTitle;

  /// No description provided for @authSignOutConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous devrez saisir à nouveau vos identifiants pour accéder au tableau de bord.'**
  String get authSignOutConfirmMessage;

  /// No description provided for @authSignedOut.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes déconnecté'**
  String get authSignedOut;

  /// No description provided for @authSessionExpired.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré, veuillez vous reconnecter'**
  String get authSessionExpired;

  /// No description provided for @authShowPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get authHidePassword;

  /// No description provided for @authHeroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pilotez votre plateforme de streaming'**
  String get authHeroTitle;

  /// No description provided for @authHeroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Contenus, producteurs, abonnés et revenus : tout au même endroit.'**
  String get authHeroSubtitle;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Super admin'**
  String get roleSuperAdmin;

  /// No description provided for @roleContentManager.
  ///
  /// In fr, this message translates to:
  /// **'Gestionnaire de contenu'**
  String get roleContentManager;

  /// No description provided for @roleFinanceManager.
  ///
  /// In fr, this message translates to:
  /// **'Gestionnaire financier'**
  String get roleFinanceManager;

  /// No description provided for @roleSupportAgent.
  ///
  /// In fr, this message translates to:
  /// **'Agent support'**
  String get roleSupportAgent;

  /// No description provided for @roleAnalyst.
  ///
  /// In fr, this message translates to:
  /// **'Analyste'**
  String get roleAnalyst;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez votre réseau et réessayez.'**
  String get errorNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In fr, this message translates to:
  /// **'Session expirée, veuillez vous reconnecter.'**
  String get errorUnauthorized;

  /// No description provided for @errorServer.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur a rencontré une erreur. Réessayez plus tard.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur inattendue est survenue.'**
  String get errorUnknown;

  /// No description provided for @errorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Oups, quelque chose s\'est mal passé'**
  String get errorTitle;

  /// No description provided for @themeLight.
  ///
  /// In fr, this message translates to:
  /// **'Thème clair'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In fr, this message translates to:
  /// **'Thème sombre'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Thème système'**
  String get themeSystem;

  /// No description provided for @languageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageLabel;

  /// No description provided for @uploadChooseVideo.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un fichier vidéo'**
  String get uploadChooseVideo;

  /// No description provided for @uploadPreparing.
  ///
  /// In fr, this message translates to:
  /// **'Préparation de l\'envoi…'**
  String get uploadPreparing;

  /// No description provided for @uploadProcessing.
  ///
  /// In fr, this message translates to:
  /// **'Fichier envoyé — traitement en cours (quelques minutes selon la taille)…'**
  String get uploadProcessing;

  /// No description provided for @uploadReady.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo prête'**
  String get uploadReady;

  /// No description provided for @uploadReplace.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get uploadReplace;

  /// No description provided for @uploadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec de l\'envoi'**
  String get uploadFailed;

  /// No description provided for @uploadTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Traitement trop long — vérifiez le statut plus tard.'**
  String get uploadTooLong;

  /// No description provided for @uploadProcessingFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le traitement de la vidéo a échoué.'**
  String get uploadProcessingFailed;

  /// No description provided for @contentTypeMovie.
  ///
  /// In fr, this message translates to:
  /// **'Film'**
  String get contentTypeMovie;

  /// No description provided for @contentTypeSeries.
  ///
  /// In fr, this message translates to:
  /// **'Série'**
  String get contentTypeSeries;

  /// No description provided for @contentTypeDocumentary.
  ///
  /// In fr, this message translates to:
  /// **'Documentaire'**
  String get contentTypeDocumentary;

  /// No description provided for @contentTypeShort.
  ///
  /// In fr, this message translates to:
  /// **'Court-métrage'**
  String get contentTypeShort;

  /// No description provided for @contentStatusDraft.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get contentStatusDraft;

  /// No description provided for @contentStatusProcessing.
  ///
  /// In fr, this message translates to:
  /// **'En traitement'**
  String get contentStatusProcessing;

  /// No description provided for @contentStatusPublished.
  ///
  /// In fr, this message translates to:
  /// **'Publié'**
  String get contentStatusPublished;

  /// No description provided for @contentStatusArchived.
  ///
  /// In fr, this message translates to:
  /// **'Archivé'**
  String get contentStatusArchived;

  /// No description provided for @trialStatusAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get trialStatusAvailable;

  /// No description provided for @trialStatusActive.
  ///
  /// In fr, this message translates to:
  /// **'Essai en cours'**
  String get trialStatusActive;

  /// No description provided for @trialStatusExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expiré'**
  String get trialStatusExpired;

  /// No description provided for @trialStatusConverted.
  ///
  /// In fr, this message translates to:
  /// **'Converti'**
  String get trialStatusConverted;

  /// No description provided for @navFeatured.
  ///
  /// In fr, this message translates to:
  /// **'À la une'**
  String get navFeatured;

  /// No description provided for @navAds.
  ///
  /// In fr, this message translates to:
  /// **'Publicités'**
  String get navAds;

  /// No description provided for @navPlans.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements'**
  String get navPlans;

  /// No description provided for @navVideoLibrary.
  ///
  /// In fr, this message translates to:
  /// **'Vidéothèque'**
  String get navVideoLibrary;

  /// No description provided for @contentStatusScheduled.
  ///
  /// In fr, this message translates to:
  /// **'Programmé'**
  String get contentStatusScheduled;

  /// No description provided for @navWithdrawals.
  ///
  /// In fr, this message translates to:
  /// **'Retraits'**
  String get navWithdrawals;

  /// No description provided for @commonImageFormat.
  ///
  /// In fr, this message translates to:
  /// **'Format non accepté : choisissez une image JPEG, PNG ou WebP'**
  String get commonImageFormat;

  /// No description provided for @commonImageTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Image trop lourde (5 Mo maximum)'**
  String get commonImageTooLarge;

  /// No description provided for @contentsAccess.
  ///
  /// In fr, this message translates to:
  /// **'Accès'**
  String get contentsAccess;

  /// No description provided for @contentsActors.
  ///
  /// In fr, this message translates to:
  /// **'Acteurs'**
  String get contentsActors;

  /// No description provided for @contentsAddEpisode.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un épisode'**
  String get contentsAddEpisode;

  /// No description provided for @contentsAddPreview.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un aperçu'**
  String get contentsAddPreview;

  /// No description provided for @contentsAddSeason.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une saison'**
  String get contentsAddSeason;

  /// No description provided for @contentsAddSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Renseignez les informations du film ou de la série'**
  String get contentsAddSubtitle;

  /// No description provided for @contentsAddTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau contenu'**
  String get contentsAddTitle;

  /// No description provided for @contentsAddTrailer.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une bande-annonce'**
  String get contentsAddTrailer;

  /// No description provided for @contentsAddVideo.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter la vidéo'**
  String get contentsAddVideo;

  /// No description provided for @contentsArchive.
  ///
  /// In fr, this message translates to:
  /// **'Archiver'**
  String get contentsArchive;

  /// No description provided for @contentsArchiveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le contenu ne sera plus visible par les utilisateurs.'**
  String get contentsArchiveMessage;

  /// No description provided for @contentsArchiveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Archiver « {title} » ?'**
  String contentsArchiveTitle(String title);

  /// No description provided for @contentsArchived.
  ///
  /// In fr, this message translates to:
  /// **'Contenu archivé'**
  String get contentsArchived;

  /// No description provided for @contentsAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Zone de disponibilité'**
  String get contentsAvailability;

  /// No description provided for @contentsAvailabilityExclusive.
  ///
  /// In fr, this message translates to:
  /// **'Exclusif à certains pays'**
  String get contentsAvailabilityExclusive;

  /// No description provided for @contentsAvailabilityGlobal.
  ///
  /// In fr, this message translates to:
  /// **'Disponible partout'**
  String get contentsAvailabilityGlobal;

  /// No description provided for @contentsBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get contentsBack;

  /// No description provided for @contentsBanner.
  ///
  /// In fr, this message translates to:
  /// **'Bannière'**
  String get contentsBanner;

  /// No description provided for @contentsColumnContent.
  ///
  /// In fr, this message translates to:
  /// **'Contenu'**
  String get contentsColumnContent;

  /// No description provided for @contentsCreated.
  ///
  /// In fr, this message translates to:
  /// **'Contenu créé avec succès'**
  String get contentsCreated;

  /// No description provided for @contentsDirectors.
  ///
  /// In fr, this message translates to:
  /// **'Réalisation'**
  String get contentsDirectors;

  /// No description provided for @contentsEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le contenu'**
  String get contentsEditTitle;

  /// No description provided for @contentsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contenu pour le moment'**
  String get contentsEmpty;

  /// No description provided for @contentsEpisodeCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun épisode} =1{1 épisode} other{{count} épisodes}}'**
  String contentsEpisodeCount(int count);

  /// No description provided for @contentsEpisodeFillFirst.
  ///
  /// In fr, this message translates to:
  /// **'Renseignez le numéro et le titre de l\'épisode pour pouvoir envoyer la vidéo.'**
  String get contentsEpisodeFillFirst;

  /// No description provided for @contentsEpisodeNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro d\'épisode'**
  String get contentsEpisodeNumber;

  /// No description provided for @contentsEpisodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre de l\'épisode'**
  String get contentsEpisodeTitle;

  /// No description provided for @contentsMainVideo.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo principale'**
  String get contentsMainVideo;

  /// No description provided for @contentsMaturity.
  ///
  /// In fr, this message translates to:
  /// **'Public cible'**
  String get contentsMaturity;

  /// No description provided for @contentsNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau contenu'**
  String get contentsNew;

  /// No description provided for @contentsNewPerson.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle personne'**
  String get contentsNewPerson;

  /// No description provided for @contentsNewPersonHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez-la ensuite au casting'**
  String get contentsNewPersonHint;

  /// No description provided for @contentsNoRentalPrice.
  ///
  /// In fr, this message translates to:
  /// **'Aucun prix de location défini'**
  String get contentsNoRentalPrice;

  /// No description provided for @contentsNoRevenue.
  ///
  /// In fr, this message translates to:
  /// **'Aucun revenu enregistré pour le moment'**
  String get contentsNoRevenue;

  /// No description provided for @contentsNoSeason.
  ///
  /// In fr, this message translates to:
  /// **'Aucune saison pour le moment'**
  String get contentsNoSeason;

  /// No description provided for @contentsNoVideo.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo pour le moment'**
  String get contentsNoVideo;

  /// No description provided for @contentsOriginCountry.
  ///
  /// In fr, this message translates to:
  /// **'Pays d\'origine'**
  String get contentsOriginCountry;

  /// No description provided for @contentsPayoutLine.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min · {rentals} locations'**
  String contentsPayoutLine(String minutes, String rentals);

  /// No description provided for @contentsPersonBio.
  ///
  /// In fr, this message translates to:
  /// **'Biographie'**
  String get contentsPersonBio;

  /// No description provided for @contentsPersonCreated.
  ///
  /// In fr, this message translates to:
  /// **'Personne créée'**
  String get contentsPersonCreated;

  /// No description provided for @contentsPoster.
  ///
  /// In fr, this message translates to:
  /// **'Affiche'**
  String get contentsPoster;

  /// No description provided for @contentsPreviews.
  ///
  /// In fr, this message translates to:
  /// **'Aperçus'**
  String get contentsPreviews;

  /// No description provided for @contentsProducer.
  ///
  /// In fr, this message translates to:
  /// **'Producteur'**
  String get contentsProducer;

  /// No description provided for @contentsPublish.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get contentsPublish;

  /// No description provided for @contentsPublishMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le contenu sera visible par les utilisateurs.'**
  String get contentsPublishMessage;

  /// No description provided for @contentsPublishTitle.
  ///
  /// In fr, this message translates to:
  /// **'Publier « {title} » ?'**
  String contentsPublishTitle(String title);

  /// No description provided for @contentsPublished.
  ///
  /// In fr, this message translates to:
  /// **'Contenu publié'**
  String get contentsPublished;

  /// No description provided for @contentsPublishedAt.
  ///
  /// In fr, this message translates to:
  /// **'Publié le'**
  String get contentsPublishedAt;

  /// No description provided for @contentsReleaseYear.
  ///
  /// In fr, this message translates to:
  /// **'Année de sortie'**
  String get contentsReleaseYear;

  /// No description provided for @contentsRentals.
  ///
  /// In fr, this message translates to:
  /// **'Locations'**
  String get contentsRentals;

  /// No description provided for @contentsSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher par titre…'**
  String get contentsSearchHint;

  /// No description provided for @contentsSeasonCreated.
  ///
  /// In fr, this message translates to:
  /// **'Saison créée'**
  String get contentsSeasonCreated;

  /// No description provided for @contentsSeasonLabel.
  ///
  /// In fr, this message translates to:
  /// **'Saison {number}'**
  String contentsSeasonLabel(int number);

  /// No description provided for @contentsSeasonNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de saison'**
  String get contentsSeasonNumber;

  /// No description provided for @contentsSectionCast.
  ///
  /// In fr, this message translates to:
  /// **'Casting'**
  String get contentsSectionCast;

  /// No description provided for @contentsSectionDistribution.
  ///
  /// In fr, this message translates to:
  /// **'Diffusion'**
  String get contentsSectionDistribution;

  /// No description provided for @contentsSectionGeneral.
  ///
  /// In fr, this message translates to:
  /// **'Informations générales'**
  String get contentsSectionGeneral;

  /// No description provided for @contentsSectionInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get contentsSectionInfo;

  /// No description provided for @contentsSectionPromo.
  ///
  /// In fr, this message translates to:
  /// **'Bandes-annonces & aperçus'**
  String get contentsSectionPromo;

  /// No description provided for @contentsSectionRevenue.
  ///
  /// In fr, this message translates to:
  /// **'Revenus & location'**
  String get contentsSectionRevenue;

  /// No description provided for @contentsSectionSeasons.
  ///
  /// In fr, this message translates to:
  /// **'Saisons & épisodes'**
  String get contentsSectionSeasons;

  /// No description provided for @contentsSectionVisuals.
  ///
  /// In fr, this message translates to:
  /// **'Visuels'**
  String get contentsSectionVisuals;

  /// No description provided for @contentsStatAverage.
  ///
  /// In fr, this message translates to:
  /// **'moy. {value}'**
  String contentsStatAverage(String value);

  /// No description provided for @contentsStatCompletion.
  ///
  /// In fr, this message translates to:
  /// **'Taux de complétion'**
  String get contentsStatCompletion;

  /// No description provided for @contentsStatViewers.
  ///
  /// In fr, this message translates to:
  /// **'Spectateurs uniques'**
  String get contentsStatViewers;

  /// No description provided for @contentsStatViews.
  ///
  /// In fr, this message translates to:
  /// **'Vues totales'**
  String get contentsStatViews;

  /// No description provided for @contentsStatWatchTime.
  ///
  /// In fr, this message translates to:
  /// **'Temps de visionnage'**
  String get contentsStatWatchTime;

  /// No description provided for @contentsSynopsis.
  ///
  /// In fr, this message translates to:
  /// **'Synopsis'**
  String get contentsSynopsis;

  /// No description provided for @contentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get contentsTitle;

  /// No description provided for @contentsTitleOptional.
  ///
  /// In fr, this message translates to:
  /// **'Titre (optionnel)'**
  String get contentsTitleOptional;

  /// No description provided for @contentsTotalEarned.
  ///
  /// In fr, this message translates to:
  /// **'Total reversé'**
  String get contentsTotalEarned;

  /// No description provided for @contentsTrailers.
  ///
  /// In fr, this message translates to:
  /// **'Bandes-annonces'**
  String get contentsTrailers;

  /// No description provided for @contentsType.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get contentsType;

  /// No description provided for @contentsUnknownPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période inconnue'**
  String get contentsUnknownPeriod;

  /// No description provided for @contentsVideoFile.
  ///
  /// In fr, this message translates to:
  /// **'Fichier vidéo'**
  String get contentsVideoFile;

  /// No description provided for @contentsVideoTitleOptional.
  ///
  /// In fr, this message translates to:
  /// **'Titre (optionnel)'**
  String get contentsVideoTitleOptional;

  /// No description provided for @contentsVideoUploaded.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo envoyée et prête'**
  String get contentsVideoUploaded;

  /// No description provided for @contentsAccessFree.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit'**
  String get contentsAccessFree;

  /// No description provided for @contentsAccessPremium.
  ///
  /// In fr, this message translates to:
  /// **'Premium'**
  String get contentsAccessPremium;

  /// No description provided for @contentsAccessRental.
  ///
  /// In fr, this message translates to:
  /// **'Location'**
  String get contentsAccessRental;

  /// No description provided for @contentsMaturityAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout public'**
  String get contentsMaturityAll;

  /// No description provided for @contentsVideoRoleMain.
  ///
  /// In fr, this message translates to:
  /// **'Principale'**
  String get contentsVideoRoleMain;

  /// No description provided for @contentsVideoRoleTrailer.
  ///
  /// In fr, this message translates to:
  /// **'Bande-annonce'**
  String get contentsVideoRoleTrailer;

  /// No description provided for @contentsVideoRolePreview.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu'**
  String get contentsVideoRolePreview;

  /// No description provided for @contentsVideoRoleRecap.
  ///
  /// In fr, this message translates to:
  /// **'Résumé'**
  String get contentsVideoRoleRecap;

  /// No description provided for @contentsVideoReady.
  ///
  /// In fr, this message translates to:
  /// **'Prête'**
  String get contentsVideoReady;

  /// No description provided for @contentsVideoFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec'**
  String get contentsVideoFailed;

  /// No description provided for @contentsVideoNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo'**
  String get contentsVideoNone;

  /// No description provided for @contentsVideoProcessing.
  ///
  /// In fr, this message translates to:
  /// **'En traitement'**
  String get contentsVideoProcessing;

  /// No description provided for @contentsSourceSubscription.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements'**
  String get contentsSourceSubscription;

  /// No description provided for @contentsSourceRental.
  ///
  /// In fr, this message translates to:
  /// **'Locations'**
  String get contentsSourceRental;

  /// No description provided for @contentsSourceAdvertising.
  ///
  /// In fr, this message translates to:
  /// **'Publicité'**
  String get contentsSourceAdvertising;

  /// No description provided for @contentsPublishNow.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get contentsPublishNow;

  /// No description provided for @contentsSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Programmer'**
  String get contentsSchedule;

  /// No description provided for @contentsReschedule.
  ///
  /// In fr, this message translates to:
  /// **'Publier / reprogrammer'**
  String get contentsReschedule;

  /// No description provided for @contentsScheduleDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de sortie'**
  String get contentsScheduleDate;

  /// No description provided for @contentsScheduleHint.
  ///
  /// In fr, this message translates to:
  /// **'Le contenu sera publié automatiquement à cette date.'**
  String get contentsScheduleHint;

  /// No description provided for @contentsScheduleInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une date future'**
  String get contentsScheduleInvalid;

  /// No description provided for @contentsScheduled.
  ///
  /// In fr, this message translates to:
  /// **'Publication programmée'**
  String get contentsScheduled;

  /// No description provided for @contentsScheduledFor.
  ///
  /// In fr, this message translates to:
  /// **'Sortie prévue le'**
  String get contentsScheduledFor;

  /// No description provided for @contentsUnschedule.
  ///
  /// In fr, this message translates to:
  /// **'Déprogrammer'**
  String get contentsUnschedule;

  /// No description provided for @contentsUnscheduleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la sortie de « {title} » ?'**
  String contentsUnscheduleTitle(String title);

  /// No description provided for @contentsUnscheduleMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le contenu repassera en brouillon.'**
  String get contentsUnscheduleMessage;

  /// No description provided for @contentsUnscheduled.
  ///
  /// In fr, this message translates to:
  /// **'Programmation annulée'**
  String get contentsUnscheduled;

  /// No description provided for @contentsAvailabilityGlobalHint.
  ///
  /// In fr, this message translates to:
  /// **'Disponible dans tous les pays. Pour le restreindre, modifiez le contenu.'**
  String get contentsAvailabilityGlobalHint;

  /// No description provided for @contentsAddCountries.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des pays'**
  String get contentsAddCountries;

  /// No description provided for @contentsNoCountry.
  ///
  /// In fr, this message translates to:
  /// **'Aucun pays autorisé : le contenu n\'est visible nulle part'**
  String get contentsNoCountry;

  /// No description provided for @contentsRentalPrices.
  ///
  /// In fr, this message translates to:
  /// **'Prix de location par zone'**
  String get contentsRentalPrices;

  /// No description provided for @contentsRentalPricesHint.
  ///
  /// In fr, this message translates to:
  /// **'Proposés aux utilisateurs sans abonnement payant, essai compris. Sans prix pour leur zone, pas de location'**
  String get contentsRentalPricesHint;

  /// No description provided for @contentsRentalPricesSeriesHint.
  ///
  /// In fr, this message translates to:
  /// **'Une série se loue par saison, sans abonnement payant (essai compris). Le prix ci-dessous vaut pour toute saison sans prix propre'**
  String get contentsRentalPricesSeriesHint;

  /// No description provided for @contentsSeasonPrices.
  ///
  /// In fr, this message translates to:
  /// **'Prix de la saison {number}'**
  String contentsSeasonPrices(int number);

  /// No description provided for @contentsSeasonPricesEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour reprendre le prix par défaut de la série'**
  String get contentsSeasonPricesEmptyHint;

  /// No description provided for @contentsPriceByDefault.
  ///
  /// In fr, this message translates to:
  /// **'{price} (par défaut)'**
  String contentsPriceByDefault(String price);

  /// No description provided for @contentsRentalPricesEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour retirer le prix'**
  String get contentsRentalPricesEmptyHint;

  /// No description provided for @contentsRentalDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée de location'**
  String get contentsRentalDuration;

  /// No description provided for @contentsRentalDurationHours.
  ///
  /// In fr, this message translates to:
  /// **'Durée de location (heures)'**
  String get contentsRentalDurationHours;

  /// No description provided for @contentsEditSeason.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la saison'**
  String get contentsEditSeason;

  /// No description provided for @contentsEditEpisode.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'épisode'**
  String get contentsEditEpisode;

  /// No description provided for @contentsEpisodeCreated.
  ///
  /// In fr, this message translates to:
  /// **'Épisode créé'**
  String get contentsEpisodeCreated;

  /// No description provided for @contentsCreateWithoutVideo.
  ///
  /// In fr, this message translates to:
  /// **'Créer sans vidéo'**
  String get contentsCreateWithoutVideo;

  /// No description provided for @contentsPosterUrl.
  ///
  /// In fr, this message translates to:
  /// **'URL de l\'affiche'**
  String get contentsPosterUrl;

  /// No description provided for @contentsThumbnailUrl.
  ///
  /// In fr, this message translates to:
  /// **'URL de la miniature'**
  String get contentsThumbnailUrl;

  /// No description provided for @contentsAvailableAt.
  ///
  /// In fr, this message translates to:
  /// **'Disponible à partir du'**
  String get contentsAvailableAt;

  /// No description provided for @contentsAvailableAtHint.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour une disponibilité immédiate'**
  String get contentsAvailableAtHint;

  /// No description provided for @contentsAvailableFrom.
  ///
  /// In fr, this message translates to:
  /// **'disponible le {date}'**
  String contentsAvailableFrom(String date);

  /// No description provided for @contentsNewFile.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau fichier'**
  String get contentsNewFile;

  /// No description provided for @contentsExistingVideo.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo existante'**
  String get contentsExistingVideo;

  /// No description provided for @contentsVideoAttached.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo rattachée'**
  String get contentsVideoAttached;

  /// No description provided for @contentsLibrary.
  ///
  /// In fr, this message translates to:
  /// **'Bibliothèque'**
  String get contentsLibrary;

  /// No description provided for @contentsMuxAssets.
  ///
  /// In fr, this message translates to:
  /// **'Compte Mux'**
  String get contentsMuxAssets;

  /// No description provided for @contentsLibrarySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos prêtes à être réutilisées et assets Mux à importer'**
  String get contentsLibrarySubtitle;

  /// No description provided for @contentsLibraryEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo disponible'**
  String get contentsLibraryEmpty;

  /// No description provided for @contentsUseVideo.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get contentsUseVideo;

  /// No description provided for @contentsImportVideo.
  ///
  /// In fr, this message translates to:
  /// **'Importer'**
  String get contentsImportVideo;

  /// No description provided for @contentsVideoImported.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo importée'**
  String get contentsVideoImported;

  /// No description provided for @contentsVideoAlreadyImported.
  ///
  /// In fr, this message translates to:
  /// **'Importée'**
  String get contentsVideoAlreadyImported;

  /// No description provided for @contentsVideoUsedBy.
  ///
  /// In fr, this message translates to:
  /// **'Utilisée par : {titles}'**
  String contentsVideoUsedBy(String titles);

  /// No description provided for @contentsVideoUnused.
  ///
  /// In fr, this message translates to:
  /// **'Non utilisée'**
  String get contentsVideoUnused;

  /// No description provided for @contentsLoadMore.
  ///
  /// In fr, this message translates to:
  /// **'Charger plus'**
  String get contentsLoadMore;

  /// No description provided for @contentsMarkers.
  ///
  /// In fr, this message translates to:
  /// **'Marqueurs de lecture'**
  String get contentsMarkers;

  /// No description provided for @contentsMarkersHint.
  ///
  /// In fr, this message translates to:
  /// **'Format m:ss ou h:mm:ss. Laissez vide pour retirer un marqueur.'**
  String get contentsMarkersHint;

  /// No description provided for @contentsMarkersInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Format attendu : m:ss ou h:mm:ss'**
  String get contentsMarkersInvalid;

  /// No description provided for @contentsMarkersTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Dépasse la durée de la vidéo'**
  String get contentsMarkersTooLong;

  /// No description provided for @contentsIntroStart.
  ///
  /// In fr, this message translates to:
  /// **'Début de l\'intro'**
  String get contentsIntroStart;

  /// No description provided for @contentsIntroEnd.
  ///
  /// In fr, this message translates to:
  /// **'Fin de l\'intro'**
  String get contentsIntroEnd;

  /// No description provided for @contentsCreditsStart.
  ///
  /// In fr, this message translates to:
  /// **'Début du générique de fin'**
  String get contentsCreditsStart;

  /// No description provided for @contentsIntroBothRequired.
  ///
  /// In fr, this message translates to:
  /// **'Renseignez le début et la fin de l\'intro'**
  String get contentsIntroBothRequired;

  /// No description provided for @contentsIntroOrder.
  ///
  /// In fr, this message translates to:
  /// **'La fin doit être après le début'**
  String get contentsIntroOrder;

  /// No description provided for @contentsCreditsOrder.
  ///
  /// In fr, this message translates to:
  /// **'Le générique doit commencer après l\'intro'**
  String get contentsCreditsOrder;

  /// No description provided for @dashboardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vue d\'ensemble'**
  String get dashboardTitle;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les chiffres clés de la plateforme en temps réel'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardUsers.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get dashboardUsers;

  /// No description provided for @dashboardActiveUsers.
  ///
  /// In fr, this message translates to:
  /// **'{count} actifs'**
  String dashboardActiveUsers(String count);

  /// No description provided for @dashboardProducers.
  ///
  /// In fr, this message translates to:
  /// **'Producteurs'**
  String get dashboardProducers;

  /// No description provided for @dashboardContents.
  ///
  /// In fr, this message translates to:
  /// **'Contenus'**
  String get dashboardContents;

  /// No description provided for @dashboardPublished.
  ///
  /// In fr, this message translates to:
  /// **'{count} publiés'**
  String dashboardPublished(String count);

  /// No description provided for @dashboardViews.
  ///
  /// In fr, this message translates to:
  /// **'Vues totales'**
  String get dashboardViews;

  /// No description provided for @dashboardWatchTime.
  ///
  /// In fr, this message translates to:
  /// **'Temps de visionnage'**
  String get dashboardWatchTime;

  /// No description provided for @dashboardSubscriptions.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements actifs'**
  String get dashboardSubscriptions;

  /// No description provided for @dashboardRentals.
  ///
  /// In fr, this message translates to:
  /// **'Locations'**
  String get dashboardRentals;

  /// No description provided for @dashboardRecentUsers.
  ///
  /// In fr, this message translates to:
  /// **'Derniers inscrits'**
  String get dashboardRecentUsers;

  /// No description provided for @dashboardRecentContents.
  ///
  /// In fr, this message translates to:
  /// **'Derniers contenus'**
  String get dashboardRecentContents;

  /// No description provided for @dashboardNoUsers.
  ///
  /// In fr, this message translates to:
  /// **'Aucun inscrit pour le moment'**
  String get dashboardNoUsers;

  /// No description provided for @dashboardNoContents.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contenu pour le moment'**
  String get dashboardNoContents;

  /// No description provided for @dashboardSeeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get dashboardSeeAll;

  /// No description provided for @dashboardPublicationRate.
  ///
  /// In fr, this message translates to:
  /// **'Taux de publication'**
  String get dashboardPublicationRate;

  /// No description provided for @dashboardActivationRate.
  ///
  /// In fr, this message translates to:
  /// **'Taux d\'activation'**
  String get dashboardActivationRate;

  /// No description provided for @featuredSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Contenus mis en avant sur l\'accueil de l\'application'**
  String get featuredSubtitle;

  /// No description provided for @featuredNew.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à la une'**
  String get featuredNew;

  /// No description provided for @featuredEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la mise en avant'**
  String get featuredEdit;

  /// No description provided for @featuredEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mise en avant'**
  String get featuredEmpty;

  /// No description provided for @featuredCreated.
  ///
  /// In fr, this message translates to:
  /// **'Contenu mis à la une'**
  String get featuredCreated;

  /// No description provided for @featuredRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Mise en avant retirée'**
  String get featuredRemoved;

  /// No description provided for @featuredRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer « {title} » de la une ?'**
  String featuredRemoveTitle(String title);

  /// No description provided for @featuredRemoveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le contenu reste publié, il n\'est simplement plus mis en avant.'**
  String get featuredRemoveMessage;

  /// No description provided for @featuredContent.
  ///
  /// In fr, this message translates to:
  /// **'Contenu'**
  String get featuredContent;

  /// No description provided for @featuredContentHint.
  ///
  /// In fr, this message translates to:
  /// **'Contenus publiés ou programmés uniquement'**
  String get featuredContentHint;

  /// No description provided for @featuredStartsAt.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get featuredStartsAt;

  /// No description provided for @featuredStartsAtHint.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour commencer maintenant'**
  String get featuredStartsAtHint;

  /// No description provided for @featuredEndsAt.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get featuredEndsAt;

  /// No description provided for @featuredEndsAtHint.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour ne pas fixer de fin'**
  String get featuredEndsAtHint;

  /// No description provided for @featuredNoEnd.
  ///
  /// In fr, this message translates to:
  /// **'Sans fin'**
  String get featuredNoEnd;

  /// No description provided for @featuredInvalidPeriod.
  ///
  /// In fr, this message translates to:
  /// **'La fin doit être après le début'**
  String get featuredInvalidPeriod;

  /// No description provided for @featuredPosition.
  ///
  /// In fr, this message translates to:
  /// **'Position'**
  String get featuredPosition;

  /// No description provided for @featuredPositionHint.
  ///
  /// In fr, this message translates to:
  /// **'1 = premier affiché'**
  String get featuredPositionHint;

  /// No description provided for @featuredPinned.
  ///
  /// In fr, this message translates to:
  /// **'Épinglé'**
  String get featuredPinned;

  /// No description provided for @featuredPinnedHint.
  ///
  /// In fr, this message translates to:
  /// **'Imposé à tous les profils'**
  String get featuredPinnedHint;

  /// No description provided for @featuredStateActive.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get featuredStateActive;

  /// No description provided for @featuredStateUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get featuredStateUpcoming;

  /// No description provided for @featuredStateExpired.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get featuredStateExpired;

  /// No description provided for @featuredFilterCurrent.
  ///
  /// In fr, this message translates to:
  /// **'En cours et à venir'**
  String get featuredFilterCurrent;

  /// No description provided for @plansSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Offres vendues aux utilisateurs, par durée et par zone'**
  String get plansSubtitle;

  /// No description provided for @plansNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plan'**
  String get plansNew;

  /// No description provided for @plansEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le plan'**
  String get plansEdit;

  /// No description provided for @plansEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun plan'**
  String get plansEmpty;

  /// No description provided for @plansCreated.
  ///
  /// In fr, this message translates to:
  /// **'Plan créé'**
  String get plansCreated;

  /// No description provided for @plansPlan.
  ///
  /// In fr, this message translates to:
  /// **'Plan'**
  String get plansPlan;

  /// No description provided for @plansType.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get plansType;

  /// No description provided for @plansPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get plansPrice;

  /// No description provided for @plansBenefits.
  ///
  /// In fr, this message translates to:
  /// **'Avantages'**
  String get plansBenefits;

  /// No description provided for @plansSubscribers.
  ///
  /// In fr, this message translates to:
  /// **'Abonnés'**
  String get plansSubscribers;

  /// No description provided for @plansTotalSubscriptions.
  ///
  /// In fr, this message translates to:
  /// **'{count} abonnements au total'**
  String plansTotalSubscriptions(int count);

  /// No description provided for @plansScreensCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} écran} other{{count} écrans}}'**
  String plansScreensCount(int count);

  /// No description provided for @plansOfflineShort.
  ///
  /// In fr, this message translates to:
  /// **'hors ligne'**
  String get plansOfflineShort;

  /// No description provided for @plansAllZones.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les zones'**
  String get plansAllZones;

  /// No description provided for @plansOnSale.
  ///
  /// In fr, this message translates to:
  /// **'En vente'**
  String get plansOnSale;

  /// No description provided for @plansOffSale.
  ///
  /// In fr, this message translates to:
  /// **'Retiré de la vente'**
  String get plansOffSale;

  /// No description provided for @plansOnSaleHint.
  ///
  /// In fr, this message translates to:
  /// **'Les abonnés actuels gardent leur accès si le plan est retiré'**
  String get plansOnSaleHint;

  /// No description provided for @plansAutomatic.
  ///
  /// In fr, this message translates to:
  /// **'Automatique'**
  String get plansAutomatic;

  /// No description provided for @plansTypeBasic.
  ///
  /// In fr, this message translates to:
  /// **'Basic'**
  String get plansTypeBasic;

  /// No description provided for @plansTypePremium.
  ///
  /// In fr, this message translates to:
  /// **'Premium'**
  String get plansTypePremium;

  /// No description provided for @plansTypeTrial.
  ///
  /// In fr, this message translates to:
  /// **'Essai'**
  String get plansTypeTrial;

  /// No description provided for @plansInterval.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get plansInterval;

  /// No description provided for @plansIntervalDaily.
  ///
  /// In fr, this message translates to:
  /// **'1 jour'**
  String get plansIntervalDaily;

  /// No description provided for @plansIntervalWeekly.
  ///
  /// In fr, this message translates to:
  /// **'1 semaine'**
  String get plansIntervalWeekly;

  /// No description provided for @plansIntervalMonthly.
  ///
  /// In fr, this message translates to:
  /// **'1 mois'**
  String get plansIntervalMonthly;

  /// No description provided for @plansIntervalQuarterly.
  ///
  /// In fr, this message translates to:
  /// **'3 mois'**
  String get plansIntervalQuarterly;

  /// No description provided for @plansIntervalSemiannually.
  ///
  /// In fr, this message translates to:
  /// **'6 mois'**
  String get plansIntervalSemiannually;

  /// No description provided for @plansIntervalAnnually.
  ///
  /// In fr, this message translates to:
  /// **'1 an'**
  String get plansIntervalAnnually;

  /// No description provided for @plansDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get plansDescription;

  /// No description provided for @plansQuality.
  ///
  /// In fr, this message translates to:
  /// **'Qualité maximale'**
  String get plansQuality;

  /// No description provided for @plansMaxProfiles.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de profils'**
  String get plansMaxProfiles;

  /// No description provided for @plansMaxScreens.
  ///
  /// In fr, this message translates to:
  /// **'Écrans simultanés'**
  String get plansMaxScreens;

  /// No description provided for @plansCountInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entre 1 et 10'**
  String get plansCountInvalid;

  /// No description provided for @plansOffline.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement hors connexion'**
  String get plansOffline;

  /// No description provided for @plansPriceHint.
  ///
  /// In fr, this message translates to:
  /// **'S\'applique aux nouveaux achats uniquement'**
  String get plansPriceHint;

  /// No description provided for @plansUniqueHint.
  ///
  /// In fr, this message translates to:
  /// **'Un seul plan en vente par type, durée et zone'**
  String get plansUniqueHint;

  /// No description provided for @plansLockedHint.
  ///
  /// In fr, this message translates to:
  /// **'Plan déjà souscrit : type, durée et zone ne peuvent plus changer'**
  String get plansLockedHint;

  /// No description provided for @plansTrialHint.
  ///
  /// In fr, this message translates to:
  /// **'Plan d\'essai attribué automatiquement : son offre et son prix sont fixes'**
  String get plansTrialHint;

  /// No description provided for @plansForeignCurrency.
  ///
  /// In fr, this message translates to:
  /// **'Prix en {currency}, facturé à tort comme des XOF. Retirez ce plan de la vente et créez-en un en XOF'**
  String plansForeignCurrency(String currency);

  /// No description provided for @plansDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {name} » ?'**
  String plansDeleteTitle(String name);

  /// No description provided for @plansDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce plan n\'a jamais eu d\'abonné : il sera supprimé définitivement.'**
  String get plansDeleteMessage;

  /// No description provided for @plansWithdrawMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce plan a déjà été souscrit : il sera seulement retiré de la vente, sans effet sur ses abonnés.'**
  String get plansWithdrawMessage;

  /// No description provided for @plansWithdraw.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la vente'**
  String get plansWithdraw;

  /// No description provided for @plansWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Plan retiré de la vente'**
  String get plansWithdrawn;

  /// No description provided for @producersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Producteurs'**
  String get producersTitle;

  /// No description provided for @producersSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Maisons de production, vérification et équipes'**
  String get producersSubtitle;

  /// No description provided for @producersAdd.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau producteur'**
  String get producersAdd;

  /// No description provided for @producersSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher par nom…'**
  String get producersSearchHint;

  /// No description provided for @producersColumnProducer.
  ///
  /// In fr, this message translates to:
  /// **'Producteur'**
  String get producersColumnProducer;

  /// No description provided for @producersColumnVerified.
  ///
  /// In fr, this message translates to:
  /// **'Vérification'**
  String get producersColumnVerified;

  /// No description provided for @producersVerified.
  ///
  /// In fr, this message translates to:
  /// **'Vérifié'**
  String get producersVerified;

  /// No description provided for @producersNotVerified.
  ///
  /// In fr, this message translates to:
  /// **'Non vérifié'**
  String get producersNotVerified;

  /// No description provided for @producersVerify.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get producersVerify;

  /// No description provided for @producersUnverify.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la vérification'**
  String get producersUnverify;

  /// No description provided for @producersVerifiedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Producteur vérifié'**
  String get producersVerifiedSuccess;

  /// No description provided for @producersUnverifiedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Vérification retirée'**
  String get producersUnverifiedSuccess;

  /// No description provided for @producersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun producteur trouvé'**
  String get producersEmpty;

  /// No description provided for @producersCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau producteur'**
  String get producersCreateTitle;

  /// No description provided for @producersEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier {name}'**
  String producersEditTitle(String name);

  /// No description provided for @producersOriginCountry.
  ///
  /// In fr, this message translates to:
  /// **'Pays d\'origine'**
  String get producersOriginCountry;

  /// No description provided for @producersContact.
  ///
  /// In fr, this message translates to:
  /// **'Contact'**
  String get producersContact;

  /// No description provided for @producersCreated.
  ///
  /// In fr, this message translates to:
  /// **'Producteur créé'**
  String get producersCreated;

  /// No description provided for @producersUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Producteur modifié'**
  String get producersUpdated;

  /// No description provided for @producersSlug.
  ///
  /// In fr, this message translates to:
  /// **'Slug'**
  String get producersSlug;

  /// No description provided for @producersContents.
  ///
  /// In fr, this message translates to:
  /// **'Contenus'**
  String get producersContents;

  /// No description provided for @producersTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe ({count})'**
  String producersTeam(int count);

  /// No description provided for @producersNoMembers.
  ///
  /// In fr, this message translates to:
  /// **'Aucun membre dans l\'équipe'**
  String get producersNoMembers;

  /// No description provided for @producersAddMember.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un membre'**
  String get producersAddMember;

  /// No description provided for @producersMemberLastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get producersMemberLastName;

  /// No description provided for @producersMemberFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénoms'**
  String get producersMemberFirstName;

  /// No description provided for @producersMemberAdded.
  ///
  /// In fr, this message translates to:
  /// **'Invitation envoyée'**
  String get producersMemberAdded;

  /// No description provided for @producersMemberRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Membre retiré'**
  String get producersMemberRemoved;

  /// No description provided for @producersRemoveMember.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le membre'**
  String get producersRemoveMember;

  /// No description provided for @producersRemoveMemberTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce membre ?'**
  String get producersRemoveMemberTitle;

  /// No description provided for @producersRemoveMemberMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} sera retiré de l\'équipe du producteur.'**
  String producersRemoveMemberMessage(String name);

  /// No description provided for @producersOwnerHint.
  ///
  /// In fr, this message translates to:
  /// **'Le propriétaire est désigné via un accès dédié et remplace le propriétaire actuel.'**
  String get producersOwnerHint;

  /// No description provided for @producersRoleOwner.
  ///
  /// In fr, this message translates to:
  /// **'Propriétaire'**
  String get producersRoleOwner;

  /// No description provided for @producersRoleManager.
  ///
  /// In fr, this message translates to:
  /// **'Manager'**
  String get producersRoleManager;

  /// No description provided for @producersRoleAccountant.
  ///
  /// In fr, this message translates to:
  /// **'Comptable'**
  String get producersRoleAccountant;

  /// No description provided for @producersRoleViewer.
  ///
  /// In fr, this message translates to:
  /// **'Lecteur'**
  String get producersRoleViewer;

  /// No description provided for @producersLogoUrl.
  ///
  /// In fr, this message translates to:
  /// **'URL du logo'**
  String get producersLogoUrl;

  /// No description provided for @producersInviteLinkTitle.
  ///
  /// In fr, this message translates to:
  /// **'Email non envoyé'**
  String get producersInviteLinkTitle;

  /// No description provided for @producersInviteLinkMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'invitation est créée, mais l\'email n\'est pas parti. Transmettez ce lien à {email} : il ne sera plus affiché.'**
  String producersInviteLinkMessage(String email);

  /// No description provided for @producersInviteLinkCopy.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get producersInviteLinkCopy;

  /// No description provided for @producersInviteLinkCopied.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié'**
  String get producersInviteLinkCopied;

  /// No description provided for @revenuesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Revenus'**
  String get revenuesTitle;

  /// No description provided for @revenuesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Chiffre d\'affaires, répartition et reversements aux producteurs'**
  String get revenuesSubtitle;

  /// No description provided for @revenuesTabOverview.
  ///
  /// In fr, this message translates to:
  /// **'Vue d\'ensemble'**
  String get revenuesTabOverview;

  /// No description provided for @revenuesTabProducers.
  ///
  /// In fr, this message translates to:
  /// **'Producteurs'**
  String get revenuesTabProducers;

  /// No description provided for @revenuesTabPayouts.
  ///
  /// In fr, this message translates to:
  /// **'Reversements'**
  String get revenuesTabPayouts;

  /// No description provided for @revenuesTotalGross.
  ///
  /// In fr, this message translates to:
  /// **'Chiffre d\'affaires'**
  String get revenuesTotalGross;

  /// No description provided for @revenuesProducerShare.
  ///
  /// In fr, this message translates to:
  /// **'Part producteurs'**
  String get revenuesProducerShare;

  /// No description provided for @revenuesPlatformShare.
  ///
  /// In fr, this message translates to:
  /// **'Part plateforme'**
  String get revenuesPlatformShare;

  /// No description provided for @revenuesPendingPayouts.
  ///
  /// In fr, this message translates to:
  /// **'Reversements en attente'**
  String get revenuesPendingPayouts;

  /// No description provided for @revenuesPendingCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun reversement} =1{1 reversement} other{{count} reversements}}'**
  String revenuesPendingCount(int count);

  /// No description provided for @revenuesMonthlyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Évolution mensuelle'**
  String get revenuesMonthlyTitle;

  /// No description provided for @revenuesMonthlySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Revenus bruts par source'**
  String get revenuesMonthlySubtitle;

  /// No description provided for @revenuesBySourceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Répartition par source'**
  String get revenuesBySourceTitle;

  /// No description provided for @revenuesNoData.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée de revenus pour le moment'**
  String get revenuesNoData;

  /// No description provided for @revenuesSourceSubscription.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements'**
  String get revenuesSourceSubscription;

  /// No description provided for @revenuesSourceRental.
  ///
  /// In fr, this message translates to:
  /// **'Locations'**
  String get revenuesSourceRental;

  /// No description provided for @revenuesSourceAdvertising.
  ///
  /// In fr, this message translates to:
  /// **'Publicité'**
  String get revenuesSourceAdvertising;

  /// No description provided for @revenuesProducersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Revenus par producteur'**
  String get revenuesProducersTitle;

  /// No description provided for @revenuesNoProducers.
  ///
  /// In fr, this message translates to:
  /// **'Aucun revenu producteur'**
  String get revenuesNoProducers;

  /// No description provided for @revenuesColProducer.
  ///
  /// In fr, this message translates to:
  /// **'Producteur'**
  String get revenuesColProducer;

  /// No description provided for @revenuesColGross.
  ///
  /// In fr, this message translates to:
  /// **'CA brut'**
  String get revenuesColGross;

  /// No description provided for @revenuesColProducerShare.
  ///
  /// In fr, this message translates to:
  /// **'Part producteur'**
  String get revenuesColProducerShare;

  /// No description provided for @revenuesColPlatformShare.
  ///
  /// In fr, this message translates to:
  /// **'Part plateforme'**
  String get revenuesColPlatformShare;

  /// No description provided for @revenuesColSource.
  ///
  /// In fr, this message translates to:
  /// **'Source'**
  String get revenuesColSource;

  /// No description provided for @revenuesColPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période'**
  String get revenuesColPeriod;

  /// No description provided for @revenuesColAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get revenuesColAmount;

  /// No description provided for @revenuesNoPayouts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun reversement ne correspond à ces filtres'**
  String get revenuesNoPayouts;

  /// No description provided for @revenuesFilterStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get revenuesFilterStatus;

  /// No description provided for @revenuesFilterProducer.
  ///
  /// In fr, this message translates to:
  /// **'Producteur'**
  String get revenuesFilterProducer;

  /// No description provided for @revenuesStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get revenuesStatusPending;

  /// No description provided for @revenuesStatusCalculated.
  ///
  /// In fr, this message translates to:
  /// **'Calculé'**
  String get revenuesStatusCalculated;

  /// No description provided for @revenuesStatusApproved.
  ///
  /// In fr, this message translates to:
  /// **'Approuvé'**
  String get revenuesStatusApproved;

  /// No description provided for @revenuesStatusPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get revenuesStatusPaid;

  /// No description provided for @revenuesStatusDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Contesté'**
  String get revenuesStatusDisputed;

  /// No description provided for @revenuesActionApprove.
  ///
  /// In fr, this message translates to:
  /// **'Approuver'**
  String get revenuesActionApprove;

  /// No description provided for @revenuesActionDispute.
  ///
  /// In fr, this message translates to:
  /// **'Contester'**
  String get revenuesActionDispute;

  /// No description provided for @revenuesActionDetails.
  ///
  /// In fr, this message translates to:
  /// **'Voir le détail'**
  String get revenuesActionDetails;

  /// No description provided for @revenuesApproveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Approuver ce reversement ?'**
  String get revenuesApproveTitle;

  /// No description provided for @revenuesApproveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le reversement de {amount} à {producer} sera validé pour paiement.'**
  String revenuesApproveMessage(String amount, String producer);

  /// No description provided for @revenuesDisputeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contester ce reversement ?'**
  String get revenuesDisputeTitle;

  /// No description provided for @revenuesDisputeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le reversement sera bloqué jusqu\'à résolution du litige.'**
  String get revenuesDisputeMessage;

  /// No description provided for @revenuesPaymentRef.
  ///
  /// In fr, this message translates to:
  /// **'Référence du virement'**
  String get revenuesPaymentRef;

  /// No description provided for @revenuesApproved.
  ///
  /// In fr, this message translates to:
  /// **'Reversement approuvé'**
  String get revenuesApproved;

  /// No description provided for @revenuesDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Reversement contesté'**
  String get revenuesDisputed;

  /// No description provided for @revenuesPayoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Reversement — {producer}'**
  String revenuesPayoutTitle(String producer);

  /// No description provided for @revenuesGross.
  ///
  /// In fr, this message translates to:
  /// **'CA brut'**
  String get revenuesGross;

  /// No description provided for @revenuesPlatformPart.
  ///
  /// In fr, this message translates to:
  /// **'Part plateforme'**
  String get revenuesPlatformPart;

  /// No description provided for @revenuesProducerPart.
  ///
  /// In fr, this message translates to:
  /// **'Part producteur'**
  String get revenuesProducerPart;

  /// No description provided for @revenuesWatchMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Minutes visionnées'**
  String get revenuesWatchMinutes;

  /// No description provided for @revenuesRentals.
  ///
  /// In fr, this message translates to:
  /// **'Locations'**
  String get revenuesRentals;

  /// No description provided for @revenuesPaidAt.
  ///
  /// In fr, this message translates to:
  /// **'Payé le'**
  String get revenuesPaidAt;

  /// No description provided for @revenuesDetailsByContent.
  ///
  /// In fr, this message translates to:
  /// **'Détail par contenu ({count})'**
  String revenuesDetailsByContent(int count);

  /// No description provided for @revenuesDetailMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{value} min'**
  String revenuesDetailMinutes(String value);

  /// No description provided for @revenuesDetailRentals.
  ///
  /// In fr, this message translates to:
  /// **'{count} locations'**
  String revenuesDetailRentals(int count);

  /// No description provided for @revenuesDetailAds.
  ///
  /// In fr, this message translates to:
  /// **'{count} impressions pub'**
  String revenuesDetailAds(int count);

  /// No description provided for @revenuesPeriod.
  ///
  /// In fr, this message translates to:
  /// **'{start} → {end}'**
  String revenuesPeriod(String start, String end);

  /// No description provided for @revenuesPlatformPct.
  ///
  /// In fr, this message translates to:
  /// **'{pct} — {amount}'**
  String revenuesPlatformPct(String pct, String amount);

  /// No description provided for @revenuesEstimatedPart.
  ///
  /// In fr, this message translates to:
  /// **'dont {amount} estimés'**
  String revenuesEstimatedPart(String amount);

  /// No description provided for @revenuesMonthsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mois par mois'**
  String get revenuesMonthsTitle;

  /// No description provided for @revenuesMonthsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Un mois terminé doit être figé pour que les producteurs puissent retirer leur part'**
  String get revenuesMonthsSubtitle;

  /// No description provided for @revenuesColMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get revenuesColMonth;

  /// No description provided for @revenuesEstimated.
  ///
  /// In fr, this message translates to:
  /// **'Estimé'**
  String get revenuesEstimated;

  /// No description provided for @revenuesFinalized.
  ///
  /// In fr, this message translates to:
  /// **'Figé'**
  String get revenuesFinalized;

  /// No description provided for @revenuesMonthDetails.
  ///
  /// In fr, this message translates to:
  /// **'Revenus de {month}'**
  String revenuesMonthDetails(String month);

  /// No description provided for @revenuesMonthUnallocated.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements non attribués'**
  String get revenuesMonthUnallocated;

  /// No description provided for @revenuesMonthUnallocatedHint.
  ///
  /// In fr, this message translates to:
  /// **'Aucune minute vue par des abonnés : ce montant reste à la plateforme'**
  String get revenuesMonthUnallocatedHint;

  /// No description provided for @revenuesMonthLines.
  ///
  /// In fr, this message translates to:
  /// **'Par producteur'**
  String get revenuesMonthLines;

  /// No description provided for @revenuesMonthNoLines.
  ///
  /// In fr, this message translates to:
  /// **'Aucune part producteur ce mois-ci'**
  String get revenuesMonthNoLines;

  /// No description provided for @revenuesMonthFinalizedHint.
  ///
  /// In fr, this message translates to:
  /// **'Calcul actuel. Les montants figés sont dans l\'onglet Reversements.'**
  String get revenuesMonthFinalizedHint;

  /// No description provided for @revenuesFinalize.
  ///
  /// In fr, this message translates to:
  /// **'Figer ce mois'**
  String get revenuesFinalize;

  /// No description provided for @revenuesRecompute.
  ///
  /// In fr, this message translates to:
  /// **'Recalculer ce mois'**
  String get revenuesRecompute;

  /// No description provided for @revenuesFinalizeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Figer {month} ?'**
  String revenuesFinalizeTitle(String month);

  /// No description provided for @revenuesFinalizeSummary.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun reversement ne sera créé} =1{1 reversement sera créé} other{{count} reversements seront créés}}, pour un total de {amount}.'**
  String revenuesFinalizeSummary(int count, String amount);

  /// No description provided for @revenuesFinalizeKept.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 reversement déjà approuvé, payé ou contesté ne change pas.} other{{count} reversements déjà approuvés, payés ou contestés ne changent pas.}}'**
  String revenuesFinalizeKept(int count);

  /// No description provided for @revenuesFinalizeRemoved.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 ancien reversement sera supprimé.} other{{count} anciens reversements seront supprimés.}}'**
  String revenuesFinalizeRemoved(int count);

  /// No description provided for @revenuesFinalizeEffect.
  ///
  /// In fr, this message translates to:
  /// **'Ces montants deviennent retirables par les producteurs.'**
  String get revenuesFinalizeEffect;

  /// No description provided for @revenuesFinalizeDone.
  ///
  /// In fr, this message translates to:
  /// **'Reversements calculés'**
  String get revenuesFinalizeDone;

  /// No description provided for @revenuesColEstimated.
  ///
  /// In fr, this message translates to:
  /// **'Dont estimé'**
  String get revenuesColEstimated;

  /// No description provided for @revenuesColSharePct.
  ///
  /// In fr, this message translates to:
  /// **'Taux plateforme'**
  String get revenuesColSharePct;

  /// No description provided for @revenuesShareEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le taux plateforme'**
  String get revenuesShareEdit;

  /// No description provided for @revenuesShareHint.
  ///
  /// In fr, this message translates to:
  /// **'S\'applique aux mois pas encore figés'**
  String get revenuesShareHint;

  /// No description provided for @revenuesShareLabel.
  ///
  /// In fr, this message translates to:
  /// **'Part gardée par la plateforme (%)'**
  String get revenuesShareLabel;

  /// No description provided for @revenuesShareInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Nombre entre 0 et 100'**
  String get revenuesShareInvalid;

  /// No description provided for @teamTitle.
  ///
  /// In fr, this message translates to:
  /// **'Équipe admin'**
  String get teamTitle;

  /// No description provided for @teamSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Gérez les accès au tableau de bord'**
  String get teamSubtitle;

  /// No description provided for @teamTabMembers.
  ///
  /// In fr, this message translates to:
  /// **'Membres'**
  String get teamTabMembers;

  /// No description provided for @teamTabInvitations.
  ///
  /// In fr, this message translates to:
  /// **'Invitations'**
  String get teamTabInvitations;

  /// No description provided for @teamInvite.
  ///
  /// In fr, this message translates to:
  /// **'Inviter un membre'**
  String get teamInvite;

  /// No description provided for @teamSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un membre…'**
  String get teamSearchHint;

  /// No description provided for @teamNoMembers.
  ///
  /// In fr, this message translates to:
  /// **'Aucun membre trouvé'**
  String get teamNoMembers;

  /// No description provided for @teamNoInvitations.
  ///
  /// In fr, this message translates to:
  /// **'Aucune invitation en attente'**
  String get teamNoInvitations;

  /// No description provided for @teamColMember.
  ///
  /// In fr, this message translates to:
  /// **'Membre'**
  String get teamColMember;

  /// No description provided for @teamColLastLogin.
  ///
  /// In fr, this message translates to:
  /// **'Dernière connexion'**
  String get teamColLastLogin;

  /// No description provided for @teamNever.
  ///
  /// In fr, this message translates to:
  /// **'Jamais'**
  String get teamNever;

  /// No description provided for @teamChangeRole.
  ///
  /// In fr, this message translates to:
  /// **'Changer le rôle'**
  String get teamChangeRole;

  /// No description provided for @teamDeactivate.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get teamDeactivate;

  /// No description provided for @teamReactivate.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get teamReactivate;

  /// No description provided for @teamRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get teamRemove;

  /// No description provided for @teamRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce membre ?'**
  String get teamRemoveTitle;

  /// No description provided for @teamRemoveMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} perdra l\'accès au tableau de bord admin.'**
  String teamRemoveMessage(String name);

  /// No description provided for @teamDeactivateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver ce membre ?'**
  String get teamDeactivateTitle;

  /// No description provided for @teamDeactivateMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} ne pourra plus se connecter tant qu\'il n\'est pas réactivé.'**
  String teamDeactivateMessage(String name);

  /// No description provided for @teamRoleUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Rôle mis à jour'**
  String get teamRoleUpdated;

  /// No description provided for @teamMemberUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Membre mis à jour'**
  String get teamMemberUpdated;

  /// No description provided for @teamMemberRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Membre retiré'**
  String get teamMemberRemoved;

  /// No description provided for @teamInviteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Inviter un membre'**
  String get teamInviteTitle;

  /// No description provided for @teamInviteSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Un email d\'invitation sera envoyé'**
  String get teamInviteSubtitle;

  /// No description provided for @teamInviteSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer l\'invitation'**
  String get teamInviteSend;

  /// No description provided for @teamInviteSent.
  ///
  /// In fr, this message translates to:
  /// **'Invitation envoyée'**
  String get teamInviteSent;

  /// No description provided for @teamCancelInvitation.
  ///
  /// In fr, this message translates to:
  /// **'Annuler l\'invitation'**
  String get teamCancelInvitation;

  /// No description provided for @teamCancelInvitationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette invitation ?'**
  String get teamCancelInvitationTitle;

  /// No description provided for @teamCancelInvitationMessage.
  ///
  /// In fr, this message translates to:
  /// **'{email} ne pourra plus utiliser ce lien.'**
  String teamCancelInvitationMessage(String email);

  /// No description provided for @teamInvitationCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Invitation annulée'**
  String get teamInvitationCancelled;

  /// No description provided for @teamInvitationExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expirée'**
  String get teamInvitationExpired;

  /// No description provided for @teamInvitationExpires.
  ///
  /// In fr, this message translates to:
  /// **'Expire le {date}'**
  String teamInvitationExpires(String date);

  /// No description provided for @teamInvitedBy.
  ///
  /// In fr, this message translates to:
  /// **'Invité par {name}'**
  String teamInvitedBy(String name);

  /// No description provided for @usersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get usersTitle;

  /// No description provided for @usersSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Gérez les comptes abonnés, leurs essais et leurs accès'**
  String get usersSubtitle;

  /// No description provided for @usersSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher par nom ou email…'**
  String get usersSearchHint;

  /// No description provided for @usersColumnUser.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get usersColumnUser;

  /// No description provided for @usersColumnTrial.
  ///
  /// In fr, this message translates to:
  /// **'Essai'**
  String get usersColumnTrial;

  /// No description provided for @usersColumnSignedUp.
  ///
  /// In fr, this message translates to:
  /// **'Inscrit le'**
  String get usersColumnSignedUp;

  /// No description provided for @usersFilterStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get usersFilterStatus;

  /// No description provided for @usersFilterTrial.
  ///
  /// In fr, this message translates to:
  /// **'Essai'**
  String get usersFilterTrial;

  /// No description provided for @usersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun utilisateur trouvé'**
  String get usersEmpty;

  /// No description provided for @usersNoName.
  ///
  /// In fr, this message translates to:
  /// **'Sans nom'**
  String get usersNoName;

  /// No description provided for @usersActionDetails.
  ///
  /// In fr, this message translates to:
  /// **'Voir le détail'**
  String get usersActionDetails;

  /// No description provided for @usersActionActivate.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get usersActionActivate;

  /// No description provided for @usersActionDeactivate.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get usersActionDeactivate;

  /// No description provided for @usersActionExtendTrial.
  ///
  /// In fr, this message translates to:
  /// **'Prolonger l\'essai'**
  String get usersActionExtendTrial;

  /// No description provided for @usersActivateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Activer {name} ?'**
  String usersActivateTitle(String name);

  /// No description provided for @usersDeactivateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver {name} ?'**
  String usersDeactivateTitle(String name);

  /// No description provided for @usersActivateMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'utilisateur pourra à nouveau se connecter.'**
  String get usersActivateMessage;

  /// No description provided for @usersDeactivateMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'utilisateur ne pourra plus se connecter tant que son compte est désactivé.'**
  String get usersDeactivateMessage;

  /// No description provided for @usersActivated.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur activé'**
  String get usersActivated;

  /// No description provided for @usersDeactivated.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur désactivé'**
  String get usersDeactivated;

  /// No description provided for @usersExtendTrialTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prolonger l\'essai'**
  String get usersExtendTrialTitle;

  /// No description provided for @usersExtendTrialFor.
  ///
  /// In fr, this message translates to:
  /// **'Pour {name}'**
  String usersExtendTrialFor(String name);

  /// No description provided for @usersExtendTrialDays.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de jours'**
  String get usersExtendTrialDays;

  /// No description provided for @usersExtendTrialDaysError.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un nombre entre 1 et 365'**
  String get usersExtendTrialDaysError;

  /// No description provided for @usersExtendTrialSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Prolonger'**
  String get usersExtendTrialSubmit;

  /// No description provided for @usersTrialExtended.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =1{Essai prolongé d\'1 jour} other{Essai prolongé de {days} jours}}'**
  String usersTrialExtended(int days);

  /// No description provided for @usersId.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant'**
  String get usersId;

  /// No description provided for @usersEmailVerified.
  ///
  /// In fr, this message translates to:
  /// **'Email vérifié'**
  String get usersEmailVerified;

  /// No description provided for @usersTrialEnd.
  ///
  /// In fr, this message translates to:
  /// **'Fin de l\'essai'**
  String get usersTrialEnd;

  /// No description provided for @usersSignedUpAt.
  ///
  /// In fr, this message translates to:
  /// **'Inscrit le'**
  String get usersSignedUpAt;

  /// No description provided for @usersLastSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Dernière connexion'**
  String get usersLastSignIn;

  /// No description provided for @usersPayments.
  ///
  /// In fr, this message translates to:
  /// **'Paiements'**
  String get usersPayments;

  /// No description provided for @usersSubscription.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement'**
  String get usersSubscription;

  /// No description provided for @usersSubscriptionExpires.
  ///
  /// In fr, this message translates to:
  /// **'Expire le {date}'**
  String usersSubscriptionExpires(String date);

  /// No description provided for @usersProfiles.
  ///
  /// In fr, this message translates to:
  /// **'Profils ({count})'**
  String usersProfiles(int count);

  /// No description provided for @usersProfilePrimary.
  ///
  /// In fr, this message translates to:
  /// **'Principal'**
  String get usersProfilePrimary;

  /// No description provided for @usersProfileChild.
  ///
  /// In fr, this message translates to:
  /// **'Enfant'**
  String get usersProfileChild;

  /// No description provided for @usersNoSubscription.
  ///
  /// In fr, this message translates to:
  /// **'Aucun abonnement actif'**
  String get usersNoSubscription;

  /// No description provided for @withdrawalsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Demandes des producteurs et transferts Mobile Money'**
  String get withdrawalsSubtitle;

  /// No description provided for @withdrawalsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun retrait ne correspond à ces filtres'**
  String get withdrawalsEmpty;

  /// No description provided for @withdrawalsProducer.
  ///
  /// In fr, this message translates to:
  /// **'Producteur'**
  String get withdrawalsProducer;

  /// No description provided for @withdrawalsAmountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get withdrawalsAmountLabel;

  /// No description provided for @withdrawalsAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant ({currency})'**
  String withdrawalsAmount(String currency);

  /// No description provided for @withdrawalsAmountRange.
  ///
  /// In fr, this message translates to:
  /// **'Entre {min} et {max}'**
  String withdrawalsAmountRange(String min, String max);

  /// No description provided for @withdrawalsAmountInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Montant entier, entre le minimum et le solde disponible'**
  String get withdrawalsAmountInvalid;

  /// No description provided for @withdrawalsAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte de réception'**
  String get withdrawalsAccount;

  /// No description provided for @withdrawalsAccountHint.
  ///
  /// In fr, this message translates to:
  /// **'Compte Mobile Money du producteur'**
  String get withdrawalsAccountHint;

  /// No description provided for @withdrawalsEditAccount.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le compte de réception'**
  String get withdrawalsEditAccount;

  /// No description provided for @withdrawalsNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get withdrawalsNoAccount;

  /// No description provided for @withdrawalsAccountRequired.
  ///
  /// In fr, this message translates to:
  /// **'Renseignez le compte de réception du producteur avant de lui verser de l\'argent.'**
  String get withdrawalsAccountRequired;

  /// No description provided for @withdrawalsTooLow.
  ///
  /// In fr, this message translates to:
  /// **'Solde disponible insuffisant : le minimum est de {min}. Seuls les mois figés sont retirables.'**
  String withdrawalsTooLow(String min);

  /// No description provided for @withdrawalsMethod.
  ///
  /// In fr, this message translates to:
  /// **'Opérateur'**
  String get withdrawalsMethod;

  /// No description provided for @withdrawalsPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Format international attendu, ex. +2250700000101'**
  String get withdrawalsPhoneInvalid;

  /// No description provided for @withdrawalsHolder.
  ///
  /// In fr, this message translates to:
  /// **'Nom du titulaire (optionnel)'**
  String get withdrawalsHolder;

  /// No description provided for @withdrawalsHolderInvalid.
  ///
  /// In fr, this message translates to:
  /// **'2 caractères minimum'**
  String get withdrawalsHolderInvalid;

  /// No description provided for @withdrawalsAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get withdrawalsAvailable;

  /// No description provided for @withdrawalsCredited.
  ///
  /// In fr, this message translates to:
  /// **'Parts des mois figés'**
  String get withdrawalsCredited;

  /// No description provided for @withdrawalsReserved.
  ///
  /// In fr, this message translates to:
  /// **'Retraits en cours'**
  String get withdrawalsReserved;

  /// No description provided for @withdrawalsWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Déjà versé'**
  String get withdrawalsWithdrawn;

  /// No description provided for @withdrawalsDirect.
  ///
  /// In fr, this message translates to:
  /// **'Reversement direct'**
  String get withdrawalsDirect;

  /// No description provided for @withdrawalsDirectHint.
  ///
  /// In fr, this message translates to:
  /// **'Sans demande du producteur : l\'argent part aussitôt'**
  String get withdrawalsDirectHint;

  /// No description provided for @withdrawalsNoteOptional.
  ///
  /// In fr, this message translates to:
  /// **'Note (optionnel)'**
  String get withdrawalsNoteOptional;

  /// No description provided for @withdrawalsNote.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get withdrawalsNote;

  /// No description provided for @withdrawalsSendTitle.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer l\'argent ?'**
  String get withdrawalsSendTitle;

  /// No description provided for @withdrawalsSendMessage.
  ///
  /// In fr, this message translates to:
  /// **'{amount} seront envoyés à {name} sur {method} {phone}. Un transfert parti ne peut plus être annulé.'**
  String withdrawalsSendMessage(
    String amount,
    String name,
    String method,
    String phone,
  );

  /// No description provided for @withdrawalsSendNow.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get withdrawalsSendNow;

  /// No description provided for @withdrawalsTheProducer.
  ///
  /// In fr, this message translates to:
  /// **'ce producteur'**
  String get withdrawalsTheProducer;

  /// No description provided for @withdrawalsApproveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Valider et envoyer l\'argent ?'**
  String get withdrawalsApproveTitle;

  /// No description provided for @withdrawalsResendTitle.
  ///
  /// In fr, this message translates to:
  /// **'Relancer le transfert ?'**
  String get withdrawalsResendTitle;

  /// No description provided for @withdrawalsApprove.
  ///
  /// In fr, this message translates to:
  /// **'Valider et envoyer'**
  String get withdrawalsApprove;

  /// No description provided for @withdrawalsResend.
  ///
  /// In fr, this message translates to:
  /// **'Relancer l\'envoi'**
  String get withdrawalsResend;

  /// No description provided for @withdrawalsReject.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get withdrawalsReject;

  /// No description provided for @withdrawalsRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Relever l\'état'**
  String get withdrawalsRefresh;

  /// No description provided for @withdrawalsResolve.
  ///
  /// In fr, this message translates to:
  /// **'Résoudre manuellement'**
  String get withdrawalsResolve;

  /// No description provided for @withdrawalsCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler le retrait'**
  String get withdrawalsCancel;

  /// No description provided for @withdrawalsSent.
  ///
  /// In fr, this message translates to:
  /// **'Transfert envoyé, en attente de confirmation de l\'opérateur'**
  String get withdrawalsSent;

  /// No description provided for @withdrawalsReceived.
  ///
  /// In fr, this message translates to:
  /// **'Transfert reçu par le producteur'**
  String get withdrawalsReceived;

  /// No description provided for @withdrawalsSendFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le transfert n\'a pas abouti : {reason}'**
  String withdrawalsSendFailed(String reason);

  /// No description provided for @withdrawalsRejected.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get withdrawalsRejected;

  /// No description provided for @withdrawalsCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Retrait annulé, montant rendu au solde'**
  String get withdrawalsCancelled;

  /// No description provided for @withdrawalsResolved.
  ///
  /// In fr, this message translates to:
  /// **'Retrait résolu'**
  String get withdrawalsResolved;

  /// No description provided for @withdrawalsUncertain.
  ///
  /// In fr, this message translates to:
  /// **'L\'issue du dernier envoi est inconnue : l\'argent est peut-être parti. Vérifiez chez le fournisseur, puis résolvez manuellement.'**
  String get withdrawalsUncertain;

  /// No description provided for @withdrawalsUnknownTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réponse du serveur non reçue'**
  String get withdrawalsUnknownTitle;

  /// No description provided for @withdrawalsUnknownMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le reversement a peut-être été créé et envoyé. Vérifiez la liste des retraits avant de recommencer, sinon le producteur pourrait être payé deux fois.'**
  String get withdrawalsUnknownMessage;

  /// No description provided for @withdrawalsCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler ce retrait ?'**
  String get withdrawalsCancelTitle;

  /// No description provided for @withdrawalsCancelMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le montant sera rendu au solde du producteur.'**
  String get withdrawalsCancelMessage;

  /// No description provided for @withdrawalsRejectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser la demande'**
  String get withdrawalsRejectTitle;

  /// No description provided for @withdrawalsRejectHint.
  ///
  /// In fr, this message translates to:
  /// **'Le montant est rendu au solde du producteur'**
  String get withdrawalsRejectHint;

  /// No description provided for @withdrawalsReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif du refus'**
  String get withdrawalsReason;

  /// No description provided for @withdrawalsTextTooShort.
  ///
  /// In fr, this message translates to:
  /// **'3 caractères minimum'**
  String get withdrawalsTextTooShort;

  /// No description provided for @withdrawalsResolveHint.
  ///
  /// In fr, this message translates to:
  /// **'Après vérification chez le fournisseur de paiement'**
  String get withdrawalsResolveHint;

  /// No description provided for @withdrawalsOutcome.
  ///
  /// In fr, this message translates to:
  /// **'Résultat constaté'**
  String get withdrawalsOutcome;

  /// No description provided for @withdrawalsOutcomeSucceeded.
  ///
  /// In fr, this message translates to:
  /// **'L\'argent a été reçu'**
  String get withdrawalsOutcomeSucceeded;

  /// No description provided for @withdrawalsOutcomeFailed.
  ///
  /// In fr, this message translates to:
  /// **'L\'argent n\'est pas parti'**
  String get withdrawalsOutcomeFailed;

  /// No description provided for @withdrawalsOutcomeFailedHint.
  ///
  /// In fr, this message translates to:
  /// **'Le montant redeviendra disponible : si l\'argent était en fait parti, le producteur pourrait être payé deux fois.'**
  String get withdrawalsOutcomeFailedHint;

  /// No description provided for @withdrawalsComment.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui a été vérifié'**
  String get withdrawalsComment;

  /// No description provided for @withdrawalsReferenceOptional.
  ///
  /// In fr, this message translates to:
  /// **'Référence opérateur (optionnel)'**
  String get withdrawalsReferenceOptional;

  /// No description provided for @withdrawalsReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence opérateur'**
  String get withdrawalsReference;

  /// No description provided for @withdrawalsDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retrait — {producer}'**
  String withdrawalsDetailsTitle(String producer);

  /// No description provided for @withdrawalsFee.
  ///
  /// In fr, this message translates to:
  /// **'Frais (plateforme)'**
  String get withdrawalsFee;

  /// No description provided for @withdrawalsOrigin.
  ///
  /// In fr, this message translates to:
  /// **'Origine'**
  String get withdrawalsOrigin;

  /// No description provided for @withdrawalsByAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Reversement direct'**
  String get withdrawalsByAdmin;

  /// No description provided for @withdrawalsByProducer.
  ///
  /// In fr, this message translates to:
  /// **'Demande du producteur'**
  String get withdrawalsByProducer;

  /// No description provided for @withdrawalsRequestedAt.
  ///
  /// In fr, this message translates to:
  /// **'Créé le'**
  String get withdrawalsRequestedAt;

  /// No description provided for @withdrawalsReviewedAt.
  ///
  /// In fr, this message translates to:
  /// **'Traité le'**
  String get withdrawalsReviewedAt;

  /// No description provided for @withdrawalsSentAt.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé le'**
  String get withdrawalsSentAt;

  /// No description provided for @withdrawalsCompletedAt.
  ///
  /// In fr, this message translates to:
  /// **'Terminé le'**
  String get withdrawalsCompletedAt;

  /// No description provided for @withdrawalsProvider.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get withdrawalsProvider;

  /// No description provided for @withdrawalsLastMessage.
  ///
  /// In fr, this message translates to:
  /// **'Dernier message'**
  String get withdrawalsLastMessage;

  /// No description provided for @withdrawalsProviderBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde du compte de transferts ({provider}) : {balance}'**
  String withdrawalsProviderBalance(String provider, String balance);

  /// No description provided for @withdrawalsProviderUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Solde du compte de transferts indisponible : {reason}'**
  String withdrawalsProviderUnavailable(String reason);

  /// No description provided for @withdrawalsStatusRequested.
  ///
  /// In fr, this message translates to:
  /// **'À valider'**
  String get withdrawalsStatusRequested;

  /// No description provided for @withdrawalsStatusApproved.
  ///
  /// In fr, this message translates to:
  /// **'À envoyer'**
  String get withdrawalsStatusApproved;

  /// No description provided for @withdrawalsStatusProcessing.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get withdrawalsStatusProcessing;

  /// No description provided for @withdrawalsStatusSucceeded.
  ///
  /// In fr, this message translates to:
  /// **'Versé'**
  String get withdrawalsStatusSucceeded;

  /// No description provided for @withdrawalsStatusFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échoué'**
  String get withdrawalsStatusFailed;

  /// No description provided for @withdrawalsStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get withdrawalsStatusRejected;

  /// No description provided for @withdrawalsStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get withdrawalsStatusCancelled;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
