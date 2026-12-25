import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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
/// import 'generated/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Halim Beauty Center'**
  String get appTitle;

  /// No description provided for @bookAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Réserver un rendez-vous'**
  String get bookAppointment;

  /// No description provided for @staffArea.
  ///
  /// In fr, this message translates to:
  /// **'Espace équipe'**
  String get staffArea;

  /// No description provided for @bookHint.
  ///
  /// In fr, this message translates to:
  /// **'Un service, une styliste, un horaire.'**
  String get bookHint;

  /// No description provided for @staffHint.
  ///
  /// In fr, this message translates to:
  /// **'Connexion employé ou administrateur'**
  String get staffHint;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginTitle;

  /// No description provided for @emailLabel.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get passwordLabel;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @fullNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fullNameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In fr, this message translates to:
  /// **'8 chiffres, +216 facultatif'**
  String get phoneHint;

  /// No description provided for @salonsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Salons où vous travaillez'**
  String get salonsLabel;

  /// No description provided for @sendRequest.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get sendRequest;

  /// No description provided for @alreadyAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get alreadyAccount;

  /// No description provided for @noAccountYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get noAccountYet;

  /// No description provided for @pendingTitle.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'approbation'**
  String get pendingTitle;

  /// No description provided for @pendingBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte sera activé par l\'administrateur. Vous pourrez vous connecter ensuite.'**
  String get pendingBody;

  /// No description provided for @backToLogin.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get backToLogin;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageLabel;

  /// No description provided for @frenchLabel.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get frenchLabel;

  /// No description provided for @englishLabel.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get englishLabel;

  /// No description provided for @arabicLabel.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get arabicLabel;

  /// No description provided for @languageShortFr.
  ///
  /// In fr, this message translates to:
  /// **'FR'**
  String get languageShortFr;

  /// No description provided for @languageShortEn.
  ///
  /// In fr, this message translates to:
  /// **'EN'**
  String get languageShortEn;

  /// No description provided for @languageShortAr.
  ///
  /// In fr, this message translates to:
  /// **'ع'**
  String get languageShortAr;

  /// No description provided for @themeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get themeLabel;

  /// No description provided for @themeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get themeSystem;

  /// No description provided for @aboutTitle.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In fr, this message translates to:
  /// **'Super Barber est un salon. Le paiement se fait au salon.'**
  String get aboutBody;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logout;

  /// No description provided for @logoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get logoutTitle;

  /// No description provided for @logoutBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous devrez vous reconnecter pour revenir à votre espace.'**
  String get logoutBody;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @clientHomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espace client'**
  String get clientHomeTitle;

  /// No description provided for @employeeHomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espace employé'**
  String get employeeHomeTitle;

  /// No description provided for @adminHomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espace admin'**
  String get adminHomeTitle;

  /// No description provided for @comingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Cette partie arrive dans une prochaine étape.'**
  String get comingSoon;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ requis'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail invalide'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum'**
  String get passwordTooShort;

  /// No description provided for @invalidPhone.
  ///
  /// In fr, this message translates to:
  /// **'8 chiffres, indicatif +216 facultatif'**
  String get invalidPhone;

  /// No description provided for @pickSalon.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un salon'**
  String get pickSalon;

  /// No description provided for @noSalons.
  ///
  /// In fr, this message translates to:
  /// **'Aucun salon disponible'**
  String get noSalons;

  /// No description provided for @noSalonsBody.
  ///
  /// In fr, this message translates to:
  /// **'Les salons n\'ont pas pu être chargés.'**
  String get noSalonsBody;

  /// No description provided for @errorAccountPending.
  ///
  /// In fr, this message translates to:
  /// **'Compte en attente d\'approbation.'**
  String get errorAccountPending;

  /// No description provided for @errorAccountDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte est désactivé. Contactez l\'administrateur.'**
  String get errorAccountDisabled;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailTaken.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cet e-mail.'**
  String get errorEmailTaken;

  /// No description provided for @errorInvalidLocation.
  ///
  /// In fr, this message translates to:
  /// **'Salon invalide.'**
  String get errorInvalidLocation;

  /// No description provided for @errorValidation.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez les informations saisies.'**
  String get errorValidation;

  /// No description provided for @errorRateLimited.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez plus tard.'**
  String get errorRateLimited;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez le réseau.'**
  String get errorNetwork;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue.'**
  String get errorGeneric;

  /// No description provided for @openSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get openSettings;

  /// No description provided for @changeLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Changer de langue'**
  String get changeLanguage;

  /// No description provided for @logoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Logo Halim Beauty Center'**
  String get logoLabel;

  /// No description provided for @showPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get hidePassword;

  /// No description provided for @greetingMorning.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In fr, this message translates to:
  /// **'Bon après-midi'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In fr, this message translates to:
  /// **'Bonsoir'**
  String get greetingEvening;

  /// No description provided for @reserve.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get reserve;

  /// No description provided for @openNow.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert maintenant'**
  String get openNow;

  /// No description provided for @closedNow.
  ///
  /// In fr, this message translates to:
  /// **'Fermé maintenant'**
  String get closedNow;

  /// No description provided for @callSalon.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get callSalon;

  /// No description provided for @continueAction.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continueAction;

  /// No description provided for @confirmBooking.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirmBooking;

  /// No description provided for @anyBarber.
  ///
  /// In fr, this message translates to:
  /// **'Sans préférence'**
  String get anyBarber;

  /// No description provided for @anyBarberHint.
  ///
  /// In fr, this message translates to:
  /// **'La première styliste libre'**
  String get anyBarberHint;

  /// No description provided for @nextSlot.
  ///
  /// In fr, this message translates to:
  /// **'Prochain créneau'**
  String get nextSlot;

  /// No description provided for @noNextSlot.
  ///
  /// In fr, this message translates to:
  /// **'Aucun créneau'**
  String get noNextSlot;

  /// No description provided for @morning.
  ///
  /// In fr, this message translates to:
  /// **'Matin'**
  String get morning;

  /// No description provided for @afternoon.
  ///
  /// In fr, this message translates to:
  /// **'Après-midi'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In fr, this message translates to:
  /// **'Soir'**
  String get evening;

  /// No description provided for @noSlotsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun créneau'**
  String get noSlotsTitle;

  /// No description provided for @noSlotsBody.
  ///
  /// In fr, this message translates to:
  /// **'Aucun horaire libre ce jour-là.'**
  String get noSlotsBody;

  /// No description provided for @noteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @payAtSalon.
  ///
  /// In fr, this message translates to:
  /// **'Paiement au salon'**
  String get payAtSalon;

  /// No description provided for @slotTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce créneau vient d\'être pris. Choisissez un autre horaire.'**
  String get slotTaken;

  /// No description provided for @successTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservation confirmée'**
  String get successTitle;

  /// No description provided for @addToCalendar.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au calendrier'**
  String get addToCalendar;

  /// No description provided for @share.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get share;

  /// No description provided for @backHome.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get backHome;

  /// No description provided for @myBooking.
  ///
  /// In fr, this message translates to:
  /// **'Ma réservation'**
  String get myBooking;

  /// No description provided for @findBooking.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get findBooking;

  /// No description provided for @bookingCodeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code de réservation'**
  String get bookingCodeLabel;

  /// No description provided for @cancelBooking.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation'**
  String get cancelBooking;

  /// No description provided for @cancelTooLate.
  ///
  /// In fr, this message translates to:
  /// **'L\'annulation n\'est plus possible à moins de 3 heures du rendez-vous.'**
  String get cancelTooLate;

  /// No description provided for @cancelQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette réservation ?'**
  String get cancelQuestion;

  /// No description provided for @keepBooking.
  ///
  /// In fr, this message translates to:
  /// **'Garder'**
  String get keepBooking;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get statusCancelled;

  /// No description provided for @statusConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmée'**
  String get statusConfirmed;

  /// No description provided for @statusCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get statusCompleted;

  /// No description provided for @statusNoShow.
  ///
  /// In fr, this message translates to:
  /// **'Absent'**
  String get statusNoShow;

  /// No description provided for @upcomingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ma prochaine réservation'**
  String get upcomingTitle;

  /// No description provided for @stepSalon.
  ///
  /// In fr, this message translates to:
  /// **'Salon'**
  String get stepSalon;

  /// No description provided for @stepServices.
  ///
  /// In fr, this message translates to:
  /// **'Services'**
  String get stepServices;

  /// No description provided for @stepBarber.
  ///
  /// In fr, this message translates to:
  /// **'Styliste'**
  String get stepBarber;

  /// No description provided for @stepWhen.
  ///
  /// In fr, this message translates to:
  /// **'Date et heure'**
  String get stepWhen;

  /// No description provided for @stepConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation'**
  String get stepConfirm;

  /// No description provided for @categoryHaircuts.
  ///
  /// In fr, this message translates to:
  /// **'Coupes'**
  String get categoryHaircuts;

  /// No description provided for @categoryStyling.
  ///
  /// In fr, this message translates to:
  /// **'Brushing'**
  String get categoryStyling;

  /// No description provided for @categoryColor.
  ///
  /// In fr, this message translates to:
  /// **'Coloration'**
  String get categoryColor;

  /// No description provided for @categoryTreatments.
  ///
  /// In fr, this message translates to:
  /// **'Soins capillaires'**
  String get categoryTreatments;

  /// No description provided for @categoryNails.
  ///
  /// In fr, this message translates to:
  /// **'Onglerie'**
  String get categoryNails;

  /// No description provided for @categoryFacial.
  ///
  /// In fr, this message translates to:
  /// **'Soins du visage'**
  String get categoryFacial;

  /// No description provided for @categoryBrows.
  ///
  /// In fr, this message translates to:
  /// **'Sourcils et cils'**
  String get categoryBrows;

  /// No description provided for @categoryMakeup.
  ///
  /// In fr, this message translates to:
  /// **'Maquillage'**
  String get categoryMakeup;

  /// No description provided for @categoryWaxing.
  ///
  /// In fr, this message translates to:
  /// **'Épilation'**
  String get categoryWaxing;

  /// No description provided for @categorySpa.
  ///
  /// In fr, this message translates to:
  /// **'Massage et spa'**
  String get categorySpa;

  /// No description provided for @categoryBridal.
  ///
  /// In fr, this message translates to:
  /// **'Mariage'**
  String get categoryBridal;

  /// No description provided for @categoryPermanent.
  ///
  /// In fr, this message translates to:
  /// **'Maquillage permanent et piercing'**
  String get categoryPermanent;

  /// No description provided for @categoryCoiffure.
  ///
  /// In fr, this message translates to:
  /// **'Coiffure'**
  String get categoryCoiffure;

  /// No description provided for @sectionHairStyling.
  ///
  /// In fr, this message translates to:
  /// **'Coiffage'**
  String get sectionHairStyling;

  /// No description provided for @sectionHairTreatments.
  ///
  /// In fr, this message translates to:
  /// **'Soins capillaires'**
  String get sectionHairTreatments;

  /// No description provided for @sectionHairCuts.
  ///
  /// In fr, this message translates to:
  /// **'Coupe et coloration'**
  String get sectionHairCuts;

  /// No description provided for @filterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get filterAll;

  /// No description provided for @sectionPiercing.
  ///
  /// In fr, this message translates to:
  /// **'Piercing'**
  String get sectionPiercing;

  /// No description provided for @sectionPermanentMakeup.
  ///
  /// In fr, this message translates to:
  /// **'Maquillage permanent'**
  String get sectionPermanentMakeup;

  /// No description provided for @noServices.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prestation dans cette catégorie.'**
  String get noServices;

  /// No description provided for @noBarbers.
  ///
  /// In fr, this message translates to:
  /// **'Aucune styliste disponible dans ce salon.'**
  String get noBarbers;

  /// No description provided for @phoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'8 chiffres, avec ou sans +216'**
  String get phoneInvalid;

  /// No description provided for @nameTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez votre nom (2 caractères minimum).'**
  String get nameTooShort;

  /// No description provided for @bookingNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation pour ce code et ce téléphone.'**
  String get bookingNotFound;

  /// No description provided for @bookingCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Réservation annulée.'**
  String get bookingCancelled;

  /// No description provided for @notCancellable.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation ne peut plus être annulée.'**
  String get notCancellable;

  /// No description provided for @summaryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get summaryLabel;

  /// No description provided for @priceAmount.
  ///
  /// In fr, this message translates to:
  /// **'{amount} TND'**
  String priceAmount(String amount);

  /// No description provided for @priceFrom.
  ///
  /// In fr, this message translates to:
  /// **'Dès {price}'**
  String priceFrom(String price);

  /// No description provided for @pricePerPiece.
  ///
  /// In fr, this message translates to:
  /// **'{price} / pièce'**
  String pricePerPiece(String price);

  /// No description provided for @priceFromLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prix à partir de'**
  String get priceFromLabel;

  /// No description provided for @pricePerPieceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prix par pièce'**
  String get pricePerPieceLabel;

  /// No description provided for @durationMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{count} min'**
  String durationMinutes(int count);

  /// No description provided for @shareBooking.
  ///
  /// In fr, this message translates to:
  /// **'Réservation Super Barber {code} — {salon}, le {date} à {time}.'**
  String shareBooking(String code, String salon, String date, String time);

  /// No description provided for @calendarTitle.
  ///
  /// In fr, this message translates to:
  /// **'Halim Beauty Center'**
  String get calendarTitle;

  /// No description provided for @calendarDetails.
  ///
  /// In fr, this message translates to:
  /// **'Code {code}'**
  String calendarDetails(String code);

  /// No description provided for @stepProgress.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String stepProgress(int current, int total);

  /// No description provided for @nextSlotValue.
  ///
  /// In fr, this message translates to:
  /// **'{date} · {time}'**
  String nextSlotValue(String date, String time);

  /// No description provided for @navToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In fr, this message translates to:
  /// **'Calendrier'**
  String get navCalendar;

  /// No description provided for @navAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Horaires'**
  String get navAvailability;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @navDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get navDashboard;

  /// No description provided for @navBookings.
  ///
  /// In fr, this message translates to:
  /// **'Réservations'**
  String get navBookings;

  /// No description provided for @navTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe'**
  String get navTeam;

  /// No description provided for @nextAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Prochain rendez-vous'**
  String get nextAppointment;

  /// No description provided for @noNextAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Aucun rendez-vous à venir'**
  String get noNextAppointment;

  /// No description provided for @markDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get markDone;

  /// No description provided for @markPending.
  ///
  /// In fr, this message translates to:
  /// **'Remettre en attente'**
  String get markPending;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @markNoShow.
  ///
  /// In fr, this message translates to:
  /// **'Absent'**
  String get markNoShow;

  /// No description provided for @walkIn.
  ///
  /// In fr, this message translates to:
  /// **'Client sans rendez-vous'**
  String get walkIn;

  /// No description provided for @walkInHint.
  ///
  /// In fr, this message translates to:
  /// **'Une visite ajoutée sur place, dans vos horaires.'**
  String get walkInHint;

  /// No description provided for @walkInSave.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter la visite'**
  String get walkInSave;

  /// No description provided for @adminBookForClient.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous pour une cliente'**
  String get adminBookForClient;

  /// No description provided for @adminBookForClientHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le salon, la styliste, l\'heure et la cliente.'**
  String get adminBookForClientHint;

  /// No description provided for @adminBookSave.
  ///
  /// In fr, this message translates to:
  /// **'Créer le rendez-vous'**
  String get adminBookSave;

  /// No description provided for @adminBookCreated.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous créé'**
  String get adminBookCreated;

  /// No description provided for @adminClientSearch.
  ///
  /// In fr, this message translates to:
  /// **'Chercher une cliente'**
  String get adminClientSearch;

  /// No description provided for @noEmployeeHere.
  ///
  /// In fr, this message translates to:
  /// **'Aucune styliste active dans ce salon.'**
  String get noEmployeeHere;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @dayOffTitle.
  ///
  /// In fr, this message translates to:
  /// **'Jours de congé'**
  String get dayOffTitle;

  /// No description provided for @addDayOff.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un jour'**
  String get addDayOff;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @rangesOverlap.
  ///
  /// In fr, this message translates to:
  /// **'Ces plages se chevauchent.'**
  String get rangesOverlap;

  /// No description provided for @rangeOrder.
  ///
  /// In fr, this message translates to:
  /// **'L\'heure de fin doit être après l\'heure de début.'**
  String get rangeOrder;

  /// No description provided for @clientsCanBook.
  ///
  /// In fr, this message translates to:
  /// **'Les clients peuvent réserver : {hours}'**
  String clientsCanBook(String hours);

  /// No description provided for @nothingToBook.
  ///
  /// In fr, this message translates to:
  /// **'Les clients ne peuvent pas réserver ce jour-là.'**
  String get nothingToBook;

  /// No description provided for @shiftHint.
  ///
  /// In fr, this message translates to:
  /// **'Les clients réservent seulement dans ces heures, pendant l\'ouverture du salon.'**
  String get shiftHint;

  /// No description provided for @shiftFull.
  ///
  /// In fr, this message translates to:
  /// **'Journée'**
  String get shiftFull;

  /// No description provided for @shiftSplit.
  ///
  /// In fr, this message translates to:
  /// **'Avec une pause'**
  String get shiftSplit;

  /// No description provided for @copyWeek.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lundi'**
  String get copyWeek;

  /// No description provided for @salonClosedDay.
  ///
  /// In fr, this message translates to:
  /// **'Le salon est fermé'**
  String get salonClosedDay;

  /// No description provided for @salonHoursLine.
  ///
  /// In fr, this message translates to:
  /// **'Salon {hours}'**
  String salonHoursLine(String hours);

  /// No description provided for @shiftOutside.
  ///
  /// In fr, this message translates to:
  /// **'Restez dans les horaires du salon.'**
  String get shiftOutside;

  /// No description provided for @dayOffTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce jour est déjà un congé.'**
  String get dayOffTaken;

  /// No description provided for @shiftMissing.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une plage pour chaque jour ouvert.'**
  String get shiftMissing;

  /// No description provided for @whatsapp.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @bookingDetail.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get bookingDetail;

  /// No description provided for @pendingTab.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get pendingTab;

  /// No description provided for @activeTab.
  ///
  /// In fr, this message translates to:
  /// **'Actifs'**
  String get activeTab;

  /// No description provided for @disabledTab.
  ///
  /// In fr, this message translates to:
  /// **'Désactivés'**
  String get disabledTab;

  /// No description provided for @approve.
  ///
  /// In fr, this message translates to:
  /// **'Approuver'**
  String get approve;

  /// No description provided for @disable.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get disable;

  /// No description provided for @reactivate.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get reactivate;

  /// No description provided for @assignSalons.
  ///
  /// In fr, this message translates to:
  /// **'Salons'**
  String get assignSalons;

  /// No description provided for @dashboardToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get dashboardToday;

  /// No description provided for @dashboardRevenue.
  ///
  /// In fr, this message translates to:
  /// **'Encaissé'**
  String get dashboardRevenue;

  /// No description provided for @pendingBadge.
  ///
  /// In fr, this message translates to:
  /// **'{count} en attente'**
  String pendingBadge(int count);

  /// No description provided for @editBooking.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get editBooking;

  /// No description provided for @changeBarber.
  ///
  /// In fr, this message translates to:
  /// **'Styliste'**
  String get changeBarber;

  /// No description provided for @reschedule.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel horaire'**
  String get reschedule;

  /// No description provided for @addService.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une prestation'**
  String get addService;

  /// No description provided for @serviceTakePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get serviceTakePhoto;

  /// No description provided for @editService.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la prestation'**
  String get editService;

  /// No description provided for @nameFr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en français'**
  String get nameFr;

  /// No description provided for @nameEn.
  ///
  /// In fr, this message translates to:
  /// **'Nom en anglais'**
  String get nameEn;

  /// No description provided for @nameAr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en arabe'**
  String get nameAr;

  /// No description provided for @descriptionFr.
  ///
  /// In fr, this message translates to:
  /// **'Description en français'**
  String get descriptionFr;

  /// No description provided for @descriptionEn.
  ///
  /// In fr, this message translates to:
  /// **'Description en anglais'**
  String get descriptionEn;

  /// No description provided for @descriptionAr.
  ///
  /// In fr, this message translates to:
  /// **'Description en arabe'**
  String get descriptionAr;

  /// No description provided for @priceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get priceLabel;

  /// No description provided for @durationLabel.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get durationLabel;

  /// No description provided for @activeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Active'**
  String get activeLabel;

  /// No description provided for @editSalon.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le salon'**
  String get editSalon;

  /// No description provided for @openingHours.
  ///
  /// In fr, this message translates to:
  /// **'Horaires'**
  String get openingHours;

  /// No description provided for @hoursFrom.
  ///
  /// In fr, this message translates to:
  /// **'Ouverture'**
  String get hoursFrom;

  /// No description provided for @hoursTo.
  ///
  /// In fr, this message translates to:
  /// **'Fermeture'**
  String get hoursTo;

  /// No description provided for @hoursOpenHint.
  ///
  /// In fr, this message translates to:
  /// **'Le salon est ouvert'**
  String get hoursOpenHint;

  /// No description provided for @hoursClosedHint.
  ///
  /// In fr, this message translates to:
  /// **'Le salon est fermé'**
  String get hoursClosedHint;

  /// No description provided for @closedDay.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get closedDay;

  /// No description provided for @seeDetails.
  ///
  /// In fr, this message translates to:
  /// **'Voir les détails'**
  String get seeDetails;

  /// No description provided for @hoursDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Détail des horaires'**
  String get hoursDetailsTitle;

  /// No description provided for @todayLabel.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get todayLabel;

  /// No description provided for @openUntil.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert jusqu\'à {time}'**
  String openUntil(String time);

  /// No description provided for @opensAt.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre à {time}'**
  String opensAt(String time);

  /// No description provided for @closedToday.
  ///
  /// In fr, this message translates to:
  /// **'Fermé aujourd\'hui'**
  String get closedToday;

  /// No description provided for @weekSchedule.
  ///
  /// In fr, this message translates to:
  /// **'La semaine'**
  String get weekSchedule;

  /// No description provided for @confirmDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cet élément ?'**
  String get confirmDelete;

  /// No description provided for @deleteCategory.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer {name} et toutes ses prestations ?'**
  String deleteCategory(String name);

  /// No description provided for @confirmStatus.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer ce changement ?'**
  String get confirmStatus;

  /// No description provided for @saved.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré'**
  String get saved;

  /// No description provided for @errorInUse.
  ///
  /// In fr, this message translates to:
  /// **'Cette prestation est déjà utilisée.'**
  String get errorInUse;

  /// No description provided for @errorForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Action non autorisée.'**
  String get errorForbidden;

  /// No description provided for @noBookingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun rendez-vous'**
  String get noBookingsTitle;

  /// No description provided for @noBookingsBody.
  ///
  /// In fr, this message translates to:
  /// **'Rien pour cette période.'**
  String get noBookingsBody;

  /// No description provided for @noTimeOff.
  ///
  /// In fr, this message translates to:
  /// **'Aucun jour de congé.'**
  String get noTimeOff;

  /// No description provided for @noEmployeesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Personne ici'**
  String get noEmployeesTitle;

  /// No description provided for @noEmployeesBody.
  ///
  /// In fr, this message translates to:
  /// **'Aucun compte dans cet onglet.'**
  String get noEmployeesBody;

  /// No description provided for @allLabel.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get allLabel;

  /// No description provided for @filterFrom.
  ///
  /// In fr, this message translates to:
  /// **'Du'**
  String get filterFrom;

  /// No description provided for @filterTo.
  ///
  /// In fr, this message translates to:
  /// **'Au'**
  String get filterTo;

  /// No description provided for @employeeAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Semaine type'**
  String get employeeAvailability;

  /// No description provided for @upcomingBookings.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get upcomingBookings;

  /// No description provided for @profileLocations.
  ///
  /// In fr, this message translates to:
  /// **'Salons'**
  String get profileLocations;

  /// No description provided for @walkInCreated.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous ajouté'**
  String get walkInCreated;

  /// No description provided for @addRange.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une plage'**
  String get addRange;

  /// No description provided for @removeRange.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get removeRange;

  /// No description provided for @enabledDay.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert aux réservations'**
  String get enabledDay;

  /// No description provided for @optionalPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone (facultatif)'**
  String get optionalPhone;

  /// No description provided for @salonBookings.
  ///
  /// In fr, this message translates to:
  /// **'{count} rendez-vous'**
  String salonBookings(int count);

  /// No description provided for @servicesAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Prestations'**
  String get servicesAdmin;

  /// No description provided for @salonsAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Salon'**
  String get salonsAdmin;

  /// No description provided for @confirmAction.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirmAction;

  /// No description provided for @cityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get cityLabel;

  /// No description provided for @addressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get addressLabel;

  /// No description provided for @roleClient.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get roleClient;

  /// No description provided for @roleEmployee.
  ///
  /// In fr, this message translates to:
  /// **'Employé'**
  String get roleEmployee;

  /// No description provided for @roleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Administrateur'**
  String get roleAdmin;

  /// No description provided for @roleClientHint.
  ///
  /// In fr, this message translates to:
  /// **'Créez un compte, puis réservez'**
  String get roleClientHint;

  /// No description provided for @roleEmployeeHint.
  ///
  /// In fr, this message translates to:
  /// **'Journée, calendrier et disponibilités'**
  String get roleEmployeeHint;

  /// No description provided for @roleAdminHint.
  ///
  /// In fr, this message translates to:
  /// **'Équipe, clients et chiffres du jour'**
  String get roleAdminHint;

  /// No description provided for @loginEmployee.
  ///
  /// In fr, this message translates to:
  /// **'Connexion employé'**
  String get loginEmployee;

  /// No description provided for @loginAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Connexion administrateur'**
  String get loginAdmin;

  /// No description provided for @backToHub.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get backToHub;

  /// No description provided for @switchProfile.
  ///
  /// In fr, this message translates to:
  /// **'Changer de profil'**
  String get switchProfile;

  /// No description provided for @switchProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Changer de profil ?'**
  String get switchProfileTitle;

  /// No description provided for @switchProfileBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous quittez cet espace. Un compte connecté sera déconnecté.'**
  String get switchProfileBody;

  /// No description provided for @goHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get goHome;

  /// No description provided for @lastAccess.
  ///
  /// In fr, this message translates to:
  /// **'Dernier accès'**
  String get lastAccess;

  /// No description provided for @roleMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte correspond à un autre rôle. Ouverture de votre espace.'**
  String get roleMismatch;

  /// No description provided for @roleGuest.
  ///
  /// In fr, this message translates to:
  /// **'Invité'**
  String get roleGuest;

  /// No description provided for @preferencesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get preferencesTitle;

  /// No description provided for @textSizeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get textSizeLabel;

  /// No description provided for @textSample.
  ///
  /// In fr, this message translates to:
  /// **'Aa'**
  String get textSample;

  /// No description provided for @hapticsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Vibrations'**
  String get hapticsLabel;

  /// No description provided for @accountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get accountTitle;

  /// No description provided for @changePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get changePassword;

  /// No description provided for @comingSoonRow.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt'**
  String get comingSoonRow;

  /// No description provided for @notificationsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// No description provided for @mySalons.
  ///
  /// In fr, this message translates to:
  /// **'Mes salons'**
  String get mySalons;

  /// No description provided for @accessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil et accès'**
  String get accessTitle;

  /// No description provided for @contactSalon.
  ///
  /// In fr, this message translates to:
  /// **'Contacter le salon'**
  String get contactSalon;

  /// No description provided for @privacy.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get privacy;

  /// No description provided for @terms.
  ///
  /// In fr, this message translates to:
  /// **'Conditions'**
  String get terms;

  /// No description provided for @legalUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Dernière mise à jour : 5 décembre 2026'**
  String get legalUpdated;

  /// No description provided for @privacyWhoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qui sommes-nous'**
  String get privacyWhoTitle;

  /// No description provided for @privacyWhoBody.
  ///
  /// In fr, this message translates to:
  /// **'Super Barber est l\'application de réservation de ses salons. Elle sert à prendre un rendez-vous. Le paiement se fait au salon.'**
  String get privacyWhoBody;

  /// No description provided for @privacyDataTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce que nous gardons'**
  String get privacyDataTitle;

  /// No description provided for @privacyDataBody.
  ///
  /// In fr, this message translates to:
  /// **'Nom, e-mail, téléphone, mot de passe, adresse, lien du lieu, langue choisie, et le détail de chaque réservation : salon, barbier, service, date et heure.'**
  String get privacyDataBody;

  /// No description provided for @privacyUseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi'**
  String get privacyUseTitle;

  /// No description provided for @privacyUseBody.
  ///
  /// In fr, this message translates to:
  /// **'Pour créer le compte, confirmer le rendez-vous, afficher le salon sur la carte, et permettre au salon de vous joindre.'**
  String get privacyUseBody;

  /// No description provided for @privacyShareTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qui peut le voir'**
  String get privacyShareTitle;

  /// No description provided for @privacyShareBody.
  ///
  /// In fr, this message translates to:
  /// **'Le salon et le barbier choisi voient votre nom, votre téléphone et le rendez-vous. Google ou Apple ne transmet que l\'identité nécessaire pour ouvrir le compte. Aucune carte bancaire n\'est enregistrée.'**
  String get privacyShareBody;

  /// No description provided for @privacyKeepTitle.
  ///
  /// In fr, this message translates to:
  /// **'Combien de temps'**
  String get privacyKeepTitle;

  /// No description provided for @privacyKeepBody.
  ///
  /// In fr, this message translates to:
  /// **'Le compte et les rendez-vous restent tant que le compte existe, afin que le salon conserve son historique.'**
  String get privacyKeepBody;

  /// No description provided for @privacyRightsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos choix'**
  String get privacyRightsTitle;

  /// No description provided for @privacyRightsBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez demander au salon de corriger ou de supprimer votre compte, par le téléphone affiché dans l\'application.'**
  String get privacyRightsBody;

  /// No description provided for @termsServiceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le service'**
  String get termsServiceTitle;

  /// No description provided for @termsServiceBody.
  ///
  /// In fr, this message translates to:
  /// **'L\'application permet de réserver une place dans un salon Super Barber.'**
  String get termsServiceBody;

  /// No description provided for @termsAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le compte'**
  String get termsAccountTitle;

  /// No description provided for @termsAccountBody.
  ///
  /// In fr, this message translates to:
  /// **'Le nom et le téléphone doivent être exacts, pour que le salon puisse confirmer la visite.'**
  String get termsAccountBody;

  /// No description provided for @termsBookingTitle.
  ///
  /// In fr, this message translates to:
  /// **'La réservation'**
  String get termsBookingTitle;

  /// No description provided for @termsBookingBody.
  ///
  /// In fr, this message translates to:
  /// **'Une heure confirmée est tenue pour vous. Une heure déjà enregistrée ne peut pas être choisie une seconde fois pour le même barbier. Présentez-vous à l\'heure choisie.'**
  String get termsBookingBody;

  /// No description provided for @termsPayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement'**
  String get termsPayTitle;

  /// No description provided for @termsPayBody.
  ///
  /// In fr, this message translates to:
  /// **'Le prix affiché se règle au salon. L\'application n\'encaisse pas.'**
  String get termsPayBody;

  /// No description provided for @termsCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'L\'annulation'**
  String get termsCancelTitle;

  /// No description provided for @termsCancelBody.
  ///
  /// In fr, this message translates to:
  /// **'Une réservation peut être annulée dans l\'application jusqu\'à 3 heures avant l\'heure choisie.'**
  String get termsCancelBody;

  /// No description provided for @termsChangesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les changements'**
  String get termsChangesTitle;

  /// No description provided for @termsChangesBody.
  ///
  /// In fr, this message translates to:
  /// **'Le salon peut changer ses horaires, ses prix et ses services. La version affichée au moment de la réservation s\'applique à ce rendez-vous.'**
  String get termsChangesBody;

  /// No description provided for @versionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @editProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get editProfile;

  /// No description provided for @adminShortcuts.
  ///
  /// In fr, this message translates to:
  /// **'Raccourcis'**
  String get adminShortcuts;

  /// No description provided for @directions.
  ///
  /// In fr, this message translates to:
  /// **'Itinéraire'**
  String get directions;

  /// No description provided for @closeFlow.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get closeFlow;

  /// No description provided for @phonePrefix.
  ///
  /// In fr, this message translates to:
  /// **'+216'**
  String get phonePrefix;

  /// No description provided for @exitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter l\'application ?'**
  String get exitTitle;

  /// No description provided for @exitBody.
  ///
  /// In fr, this message translates to:
  /// **'Super Barber va se fermer.'**
  String get exitBody;

  /// No description provided for @exitAction.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get exitAction;

  /// No description provided for @chartTitle.
  ///
  /// In fr, this message translates to:
  /// **'7 derniers jours'**
  String get chartTitle;

  /// No description provided for @guestName.
  ///
  /// In fr, this message translates to:
  /// **'Invité'**
  String get guestName;

  /// No description provided for @demoVersionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Version de test'**
  String get demoVersionLabel;

  /// No description provided for @serverUnreachableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Serveur injoignable'**
  String get serverUnreachableTitle;

  /// No description provided for @apiConfigTitle.
  ///
  /// In fr, this message translates to:
  /// **'Configuration manquante'**
  String get apiConfigTitle;

  /// No description provided for @apiConfigBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette version n\'a pas d\'adresse de serveur. Reconstruisez l\'application avec API_URL.'**
  String get apiConfigBody;

  /// No description provided for @bookNow.
  ///
  /// In fr, this message translates to:
  /// **'Réserver maintenant'**
  String get bookNow;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get navHistory;

  /// No description provided for @chooseBarber.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la styliste'**
  String get chooseBarber;

  /// No description provided for @barberChosen.
  ///
  /// In fr, this message translates to:
  /// **'Votre styliste'**
  String get barberChosen;

  /// No description provided for @chooseTime.
  ///
  /// In fr, this message translates to:
  /// **'Choisir l\'heure'**
  String get chooseTime;

  /// No description provided for @yourDetails.
  ///
  /// In fr, this message translates to:
  /// **'Vos coordonnées'**
  String get yourDetails;

  /// No description provided for @confirmReservation.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la réservation'**
  String get confirmReservation;

  /// No description provided for @servicesCountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Services'**
  String get servicesCountLabel;

  /// No description provided for @changeSalon.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get changeSalon;

  /// No description provided for @chooseSalon.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un salon'**
  String get chooseSalon;

  /// No description provided for @dayLabel.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get dayLabel;

  /// No description provided for @timeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get timeLabel;

  /// No description provided for @newBooking.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle réservation'**
  String get newBooking;

  /// No description provided for @arriveEarly.
  ///
  /// In fr, this message translates to:
  /// **'Merci d\'arriver 5 minutes avant.'**
  String get arriveEarly;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation ici'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Après une réservation, elle apparaît sur cet appareil.'**
  String get historyEmptyBody;

  /// No description provided for @findWithCode.
  ///
  /// In fr, this message translates to:
  /// **'Retrouver avec un code'**
  String get findWithCode;

  /// No description provided for @clientLabel.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get clientLabel;

  /// No description provided for @dateLabel.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @barberLabel.
  ///
  /// In fr, this message translates to:
  /// **'Styliste'**
  String get barberLabel;

  /// No description provided for @barbersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nos stylistes'**
  String get barbersTitle;

  /// No description provided for @toPayLabel.
  ///
  /// In fr, this message translates to:
  /// **'À payer'**
  String get toPayLabel;

  /// No description provided for @codeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @navDashShort.
  ///
  /// In fr, this message translates to:
  /// **'Tableau'**
  String get navDashShort;

  /// No description provided for @navBookShort.
  ///
  /// In fr, this message translates to:
  /// **'Agenda'**
  String get navBookShort;

  /// No description provided for @navTeamShort.
  ///
  /// In fr, this message translates to:
  /// **'Équipe'**
  String get navTeamShort;

  /// No description provided for @navClientsShort.
  ///
  /// In fr, this message translates to:
  /// **'Clients'**
  String get navClientsShort;

  /// No description provided for @navSetShort.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get navSetShort;

  /// No description provided for @clientsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Clients'**
  String get clientsTitle;

  /// No description provided for @recentClients.
  ///
  /// In fr, this message translates to:
  /// **'Clients récents'**
  String get recentClients;

  /// No description provided for @viewAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get viewAll;

  /// No description provided for @barberOnDuty.
  ///
  /// In fr, this message translates to:
  /// **'En service'**
  String get barberOnDuty;

  /// No description provided for @barberOff.
  ///
  /// In fr, this message translates to:
  /// **'Absent'**
  String get barberOff;

  /// No description provided for @lastVisit.
  ///
  /// In fr, this message translates to:
  /// **'Dernière visite {date}'**
  String lastVisit(String date);

  /// No description provided for @noVisitYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de visite'**
  String get noVisitYet;

  /// No description provided for @addEmployee.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un employé'**
  String get addEmployee;

  /// No description provided for @addClient.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un client'**
  String get addClient;

  /// No description provided for @professionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Profession (facultatif)'**
  String get professionLabel;

  /// No description provided for @noClientsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun client'**
  String get noClientsTitle;

  /// No description provided for @noClientsBody.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un client avec son nom et son téléphone.'**
  String get noClientsBody;

  /// No description provided for @clientAdded.
  ///
  /// In fr, this message translates to:
  /// **'Client ajouté'**
  String get clientAdded;

  /// No description provided for @employeeAdded.
  ///
  /// In fr, this message translates to:
  /// **'Employé ajouté'**
  String get employeeAdded;

  /// No description provided for @errorPhoneTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro est déjà enregistré.'**
  String get errorPhoneTaken;

  /// No description provided for @errorAccountInUse.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a des rendez-vous.'**
  String get errorAccountInUse;

  /// No description provided for @whatsappLabel.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp'**
  String get whatsappLabel;

  /// No description provided for @mapLinkLabel.
  ///
  /// In fr, this message translates to:
  /// **'Lien Google Maps ou Apple Plans'**
  String get mapLinkLabel;

  /// No description provided for @mapLinkHint.
  ///
  /// In fr, this message translates to:
  /// **'Ou collez le lien du lieu'**
  String get mapLinkHint;

  /// No description provided for @pickOnMap.
  ///
  /// In fr, this message translates to:
  /// **'Choisir sur la carte'**
  String get pickOnMap;

  /// No description provided for @useThisPlace.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser ce lieu'**
  String get useThisPlace;

  /// No description provided for @mapLinkAdded.
  ///
  /// In fr, this message translates to:
  /// **'Lien du lieu ajouté.'**
  String get mapLinkAdded;

  /// No description provided for @mapLinkPasteHint.
  ///
  /// In fr, this message translates to:
  /// **'Dans la carte, partagez le lieu et copiez le lien.'**
  String get mapLinkPasteHint;

  /// No description provided for @mapOpenFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir la carte.'**
  String get mapOpenFailed;

  /// No description provided for @mapLinkInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez un lien Google Maps ou Apple Plans.'**
  String get mapLinkInvalid;

  /// No description provided for @facebookLabel.
  ///
  /// In fr, this message translates to:
  /// **'Facebook (facultatif)'**
  String get facebookLabel;

  /// No description provided for @instagramLabel.
  ///
  /// In fr, this message translates to:
  /// **'Instagram (facultatif)'**
  String get instagramLabel;

  /// No description provided for @tiktokLabel.
  ///
  /// In fr, this message translates to:
  /// **'TikTok (facultatif)'**
  String get tiktokLabel;

  /// No description provided for @freeSlot.
  ///
  /// In fr, this message translates to:
  /// **'Libre'**
  String get freeSlot;

  /// No description provided for @reservedSlot.
  ///
  /// In fr, this message translates to:
  /// **'Réservé'**
  String get reservedSlot;

  /// No description provided for @openScheduleHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une heure libre. Les heures réservées ne se sélectionnent pas.'**
  String get openScheduleHint;

  /// No description provided for @visitBusyHint.
  ///
  /// In fr, this message translates to:
  /// **'Cette visite dure {minutes} min. Le barbier reste occupé jusqu\'à la fin : un autre client ne peut pas prendre ce créneau.'**
  String visitBusyHint(int minutes);

  /// No description provided for @acceptBooking.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get acceptBooking;

  /// No description provided for @bookingOpen.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'un barbier'**
  String get bookingOpen;

  /// No description provided for @errorAlreadyAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Un barbier a déjà accepté ce rendez-vous.'**
  String get errorAlreadyAccepted;

  /// No description provided for @openMap.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le plan'**
  String get openMap;

  /// No description provided for @editClient.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le client'**
  String get editClient;

  /// No description provided for @editEmployee.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'employé'**
  String get editEmployee;

  /// No description provided for @deleteClientTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce client ?'**
  String get deleteClientTitle;

  /// No description provided for @deleteEmployeeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cet employé ?'**
  String get deleteEmployeeTitle;

  /// No description provided for @passwordOptional.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe (facultatif)'**
  String get passwordOptional;

  /// No description provided for @chartEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation ces 7 jours.'**
  String get chartEmpty;

  /// No description provided for @chartRange.
  ///
  /// In fr, this message translates to:
  /// **'7 jours'**
  String get chartRange;

  /// No description provided for @continueGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get continueGoogle;

  /// No description provided for @continueApple.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Apple'**
  String get continueApple;

  /// No description provided for @socialHint.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver cet appareil.'**
  String get socialHint;

  /// No description provided for @errorSocialUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Cette connexion n\'est pas encore configurée.'**
  String get errorSocialUnavailable;

  /// No description provided for @errorEmailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le compte n\'a pas fourni d\'adresse e-mail.'**
  String get errorEmailRequired;

  /// No description provided for @snackSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'C\'est fait'**
  String get snackSuccessTitle;

  /// No description provided for @snackFailureTitle.
  ///
  /// In fr, this message translates to:
  /// **'Erreur'**
  String get snackFailureTitle;

  /// No description provided for @snackWarningTitle.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier'**
  String get snackWarningTitle;

  /// No description provided for @snackInfoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get snackInfoTitle;

  /// No description provided for @joinTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer votre compte'**
  String get joinTitle;

  /// No description provided for @joinHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom, e-mail et téléphone pour réserver.'**
  String get joinHint;

  /// No description provided for @passwordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get passwordMismatch;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPasswordLabel;

  /// No description provided for @joinOr.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get joinOr;

  /// No description provided for @joinSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get joinSubmit;

  /// No description provided for @salonReach.
  ///
  /// In fr, this message translates to:
  /// **'Le salon'**
  String get salonReach;

  /// No description provided for @messageWhatsapp.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp'**
  String get messageWhatsapp;

  /// No description provided for @followFacebook.
  ///
  /// In fr, this message translates to:
  /// **'Facebook'**
  String get followFacebook;

  /// No description provided for @followInstagram.
  ///
  /// In fr, this message translates to:
  /// **'Instagram'**
  String get followInstagram;

  /// No description provided for @followTiktok.
  ///
  /// In fr, this message translates to:
  /// **'TikTok'**
  String get followTiktok;

  /// No description provided for @mapGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Google Maps'**
  String get mapGoogle;

  /// No description provided for @mapApple.
  ///
  /// In fr, this message translates to:
  /// **'Plans Apple'**
  String get mapApple;

  /// No description provided for @mapLinkWaiting.
  ///
  /// In fr, this message translates to:
  /// **'Le lieu s\'affiche sur la carte.'**
  String get mapLinkWaiting;

  /// No description provided for @openItinerary.
  ///
  /// In fr, this message translates to:
  /// **'Itinéraire'**
  String get openItinerary;

  /// No description provided for @mapSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un lieu…'**
  String get mapSearchHint;

  /// No description provided for @mapNoResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun lieu trouvé.'**
  String get mapNoResults;

  /// No description provided for @mapCredit.
  ///
  /// In fr, this message translates to:
  /// **'© Esri, OpenStreetMap'**
  String get mapCredit;

  /// No description provided for @mapRecenter.
  ///
  /// In fr, this message translates to:
  /// **'Recentrer'**
  String get mapRecenter;

  /// No description provided for @ordersToday.
  ///
  /// In fr, this message translates to:
  /// **'Commandes du jour'**
  String get ordersToday;

  /// No description provided for @seeAllOrders.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les commandes'**
  String get seeAllOrders;

  /// No description provided for @orderStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get orderStatus;

  /// No description provided for @mapMyPosition.
  ///
  /// In fr, this message translates to:
  /// **'Ma position'**
  String get mapMyPosition;

  /// No description provided for @mapZoomIn.
  ///
  /// In fr, this message translates to:
  /// **'Zoom avant'**
  String get mapZoomIn;

  /// No description provided for @mapZoomOut.
  ///
  /// In fr, this message translates to:
  /// **'Zoom arrière'**
  String get mapZoomOut;

  /// No description provided for @mapStyleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Style de carte'**
  String get mapStyleTitle;

  /// No description provided for @mapStyleStreet.
  ///
  /// In fr, this message translates to:
  /// **'Rues'**
  String get mapStyleStreet;

  /// No description provided for @mapStyleSatellite.
  ///
  /// In fr, this message translates to:
  /// **'Satellite'**
  String get mapStyleSatellite;

  /// No description provided for @mapCreditSatellite.
  ///
  /// In fr, this message translates to:
  /// **'© Esri'**
  String get mapCreditSatellite;

  /// No description provided for @mapTapHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez la carte pour placer le repère.'**
  String get mapTapHint;

  /// No description provided for @mapLookingUp.
  ///
  /// In fr, this message translates to:
  /// **'Recherche du lieu…'**
  String get mapLookingUp;

  /// No description provided for @locationExplainTitle.
  ///
  /// In fr, this message translates to:
  /// **'Position du téléphone'**
  String get locationExplainTitle;

  /// No description provided for @locationExplainBody.
  ///
  /// In fr, this message translates to:
  /// **'Super Barber utilise la position de ce téléphone pour centrer la carte sur vous.'**
  String get locationExplainBody;

  /// No description provided for @locationOffTitle.
  ///
  /// In fr, this message translates to:
  /// **'La position est désactivée'**
  String get locationOffTitle;

  /// No description provided for @locationOffBody.
  ///
  /// In fr, this message translates to:
  /// **'Activez la localisation dans les réglages du téléphone, puis revenez à la carte.'**
  String get locationOffBody;

  /// No description provided for @locationBlockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'La position est bloquée'**
  String get locationBlockedTitle;

  /// No description provided for @locationBlockedBody.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez la localisation pour Super Barber dans les réglages du téléphone.'**
  String get locationBlockedBody;

  /// No description provided for @locationFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lire votre position.'**
  String get locationFailed;

  /// No description provided for @locationDenied.
  ///
  /// In fr, this message translates to:
  /// **'La localisation n\'a pas été autorisée.'**
  String get locationDenied;

  /// No description provided for @reviewBooking.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get reviewBooking;

  /// No description provided for @bookedAs.
  ///
  /// In fr, this message translates to:
  /// **'Au nom de {name}'**
  String bookedAs(String name);

  /// No description provided for @pullToRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Tirer pour actualiser'**
  String get pullToRefresh;

  /// No description provided for @walletTitle.
  ///
  /// In fr, this message translates to:
  /// **'Portefeuille'**
  String get walletTitle;

  /// No description provided for @walletBenefit.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfice'**
  String get walletBenefit;

  /// No description provided for @walletHint.
  ///
  /// In fr, this message translates to:
  /// **'Visites terminées, encaissées au salon.'**
  String get walletHint;

  /// No description provided for @walletWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get walletWeek;

  /// No description provided for @walletMonth.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois'**
  String get walletMonth;

  /// No description provided for @walletPickDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date'**
  String get walletPickDate;

  /// No description provided for @walletVisits.
  ///
  /// In fr, this message translates to:
  /// **'Visites'**
  String get walletVisits;

  /// No description provided for @walletAverage.
  ///
  /// In fr, this message translates to:
  /// **'Ticket moyen'**
  String get walletAverage;

  /// No description provided for @walletBySalon.
  ///
  /// In fr, this message translates to:
  /// **'Par salon'**
  String get walletBySalon;

  /// No description provided for @walletByBarber.
  ///
  /// In fr, this message translates to:
  /// **'Par barbier'**
  String get walletByBarber;

  /// No description provided for @walletDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détail'**
  String get walletDetails;

  /// No description provided for @walletEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun bénéfice'**
  String get walletEmpty;

  /// No description provided for @walletEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Les visites terminées de cette période apparaissent ici.'**
  String get walletEmptyBody;

  /// No description provided for @walletVisitCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} visites'**
  String walletVisitCount(int count);

  /// No description provided for @loginHeadlineTop.
  ///
  /// In fr, this message translates to:
  /// **'BIENVENUE'**
  String get loginHeadlineTop;

  /// No description provided for @loginHeadlineBottom.
  ///
  /// In fr, this message translates to:
  /// **'À NOUVEAU'**
  String get loginHeadlineBottom;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In fr, this message translates to:
  /// **'Demandez à un administrateur de réinitialiser votre mot de passe.'**
  String get forgotPasswordBody;

  /// No description provided for @authGranted.
  ///
  /// In fr, this message translates to:
  /// **'Authentification accordée.'**
  String get authGranted;

  /// No description provided for @authDenied.
  ///
  /// In fr, this message translates to:
  /// **'Authentification refusée.'**
  String get authDenied;

  /// No description provided for @chatTitle.
  ///
  /// In fr, this message translates to:
  /// **'Discussion'**
  String get chatTitle;

  /// No description provided for @chatOpenWithBarber.
  ///
  /// In fr, this message translates to:
  /// **'Écrire à ma coiffeuse'**
  String get chatOpenWithBarber;

  /// No description provided for @chatOpenWithClient.
  ///
  /// In fr, this message translates to:
  /// **'Écrire à la cliente'**
  String get chatOpenWithClient;

  /// No description provided for @chatEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun message pour l\'instant. Écrivez le premier !'**
  String get chatEmpty;

  /// No description provided for @chatInputHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre message…'**
  String get chatInputHint;

  /// No description provided for @chatSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get chatSend;

  /// No description provided for @chatEmoji.
  ///
  /// In fr, this message translates to:
  /// **'Émojis'**
  String get chatEmoji;

  /// No description provided for @chatAttach.
  ///
  /// In fr, this message translates to:
  /// **'Joindre un document'**
  String get chatAttach;

  /// No description provided for @chatRecord.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer un vocal'**
  String get chatRecord;

  /// No description provided for @chatRecording.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement…'**
  String get chatRecording;

  /// No description provided for @chatRecordingTimed.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement {time}'**
  String chatRecordingTimed(String time);

  /// No description provided for @chatCancelRecording.
  ///
  /// In fr, this message translates to:
  /// **'Annuler l\'enregistrement'**
  String get chatCancelRecording;

  /// No description provided for @chatSendVoice.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le vocal'**
  String get chatSendVoice;

  /// No description provided for @chatVoiceMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal'**
  String get chatVoiceMessage;

  /// No description provided for @chatPlay.
  ///
  /// In fr, this message translates to:
  /// **'Écouter'**
  String get chatPlay;

  /// No description provided for @chatPause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get chatPause;

  /// No description provided for @chatPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @chatVoice.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal'**
  String get chatVoice;

  /// No description provided for @chatCameraDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez l\'appareil photo pour envoyer une photo.'**
  String get chatCameraDenied;

  /// No description provided for @chatMicDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez le micro pour envoyer un message vocal.'**
  String get chatMicDenied;

  /// No description provided for @chatRecordFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer un vocal sur cet appareil.'**
  String get chatRecordFailed;

  /// No description provided for @chatOpenFileFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir ce fichier sur cet appareil.'**
  String get chatOpenFileFailed;

  /// No description provided for @chatDownload.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger'**
  String get chatDownload;

  /// No description provided for @chatUploading.
  ///
  /// In fr, this message translates to:
  /// **'Envoi…'**
  String get chatUploading;

  /// No description provided for @chatMediaFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le message n\'a pas pu être envoyé.'**
  String get chatMediaFailed;

  /// No description provided for @errorFileTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier dépasse 10 Mo.'**
  String get errorFileTooLarge;

  /// No description provided for @errorFileType.
  ///
  /// In fr, this message translates to:
  /// **'Ce type de fichier n\'est pas accepté.'**
  String get errorFileType;

  /// No description provided for @navMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @adminMessagesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun message entre les clientes et les employées.'**
  String get adminMessagesEmpty;

  /// No description provided for @conversationsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune discussion'**
  String get conversationsEmptyTitle;

  /// No description provided for @conversationsEmptyStaff.
  ///
  /// In fr, this message translates to:
  /// **'Les messages de vos clientes apparaîtront ici.'**
  String get conversationsEmptyStaff;

  /// No description provided for @conversationsEmptyClient.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez à votre coiffeuse depuis votre réservation : la discussion apparaîtra ici.'**
  String get conversationsEmptyClient;

  /// No description provided for @unreadMessages.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 message non lu} other{{count} messages non lus}}'**
  String unreadMessages(int count);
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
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
