// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Halim Beauty Center';

  @override
  String get bookAppointment => 'Book an appointment';

  @override
  String get staffArea => 'Staff area';

  @override
  String get bookHint => 'A service, a time, then your details.';

  @override
  String get staffHint => 'Employee or administrator sign-in';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create an account';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get phoneHint => '8 digits, +216 optional';

  @override
  String get salonsLabel => 'Salons where you work';

  @override
  String get sendRequest => 'Send request';

  @override
  String get alreadyAccount => 'Already have an account?';

  @override
  String get noAccountYet => 'No account yet?';

  @override
  String get pendingTitle => 'Waiting for approval';

  @override
  String get pendingBody =>
      'An administrator will activate your account. You can sign in after that.';

  @override
  String get backToLogin => 'Back to sign-in';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get frenchLabel => 'Français';

  @override
  String get englishLabel => 'English';

  @override
  String get arabicLabel => 'العربية';

  @override
  String get languageShortFr => 'FR';

  @override
  String get languageShortEn => 'EN';

  @override
  String get languageShortAr => 'ع';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutBody =>
      'Super Barber is one salon. Payment is made at the salon.';

  @override
  String get logout => 'Sign out';

  @override
  String get logoutTitle => 'Sign out?';

  @override
  String get logoutBody => 'You will need to sign in again to open your area.';

  @override
  String get cancel => 'Cancel';

  @override
  String get clientHomeTitle => 'Client area';

  @override
  String get employeeHomeTitle => 'Employee area';

  @override
  String get adminHomeTitle => 'Admin area';

  @override
  String get comingSoon => 'This part is coming in a later step.';

  @override
  String get retry => 'Try again';

  @override
  String get fieldRequired => 'Required field';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get invalidPhone => '8 digits, +216 optional';

  @override
  String get pickSalon => 'Choose at least one salon';

  @override
  String get noSalons => 'No salon available';

  @override
  String get noSalonsBody => 'The salons could not be loaded.';

  @override
  String get errorAccountPending => 'Account is waiting for approval.';

  @override
  String get errorAccountDisabled =>
      'This account is disabled. Contact the administrator.';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errorEmailTaken => 'An account already exists with this email.';

  @override
  String get errorInvalidLocation => 'Invalid salon.';

  @override
  String get errorValidation => 'Check the information you entered.';

  @override
  String get errorRateLimited => 'Too many attempts. Try again later.';

  @override
  String get errorNetwork => 'Could not connect. Check the network.';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get logoLabel => 'Halim Beauty Center logo';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get reserve => 'Book';

  @override
  String get openNow => 'Open now';

  @override
  String get closedNow => 'Closed now';

  @override
  String get callSalon => 'Call';

  @override
  String get continueAction => 'Continue';

  @override
  String get confirmBooking => 'Confirm';

  @override
  String get anyBarber => 'No preference';

  @override
  String get anyBarberHint => 'The first available stylist';

  @override
  String get nextSlot => 'Next time';

  @override
  String get noNextSlot => 'No time available';

  @override
  String get morning => 'Morning';

  @override
  String get afternoon => 'Afternoon';

  @override
  String get evening => 'Evening';

  @override
  String get noSlotsTitle => 'No times';

  @override
  String get noSlotsBody => 'Nothing is free on that day.';

  @override
  String get noteLabel => 'Note';

  @override
  String get payAtSalon => 'Pay at the salon';

  @override
  String get slotTaken => 'That time was just taken. Choose another.';

  @override
  String get successTitle => 'Booking confirmed';

  @override
  String get addToCalendar => 'Add to calendar';

  @override
  String get share => 'Share';

  @override
  String get backHome => 'Back to home';

  @override
  String get myBooking => 'My booking';

  @override
  String get findBooking => 'Search';

  @override
  String get bookingCodeLabel => 'Booking code';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get cancelTooLate =>
      'Cancellation is no longer possible within 3 hours of the appointment.';

  @override
  String get cancelQuestion => 'Cancel this booking?';

  @override
  String get keepBooking => 'Keep it';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusNoShow => 'No-show';

  @override
  String get upcomingTitle => 'My next booking';

  @override
  String get stepSalon => 'Salon';

  @override
  String get stepServices => 'Services';

  @override
  String get stepBarber => 'Stylist';

  @override
  String get stepWhen => 'Date and time';

  @override
  String get stepConfirm => 'Confirmation';

  @override
  String get categoryHaircuts => 'Haircuts';

  @override
  String get categoryStyling => 'Styling';

  @override
  String get categoryColor => 'Color';

  @override
  String get categoryTreatments => 'Treatments';

  @override
  String get categoryNails => 'Nails';

  @override
  String get categoryFacial => 'Facial';

  @override
  String get categoryBrows => 'Brows & Lashes';

  @override
  String get categoryMakeup => 'Makeup';

  @override
  String get categoryWaxing => 'Waxing';

  @override
  String get categorySpa => 'Massage & Spa';

  @override
  String get categoryBridal => 'Bridal';

  @override
  String get categoryPermanent => 'Permanent Makeup & Piercing';

  @override
  String get categoryCoiffure => 'Hairdressing';

  @override
  String get sectionHairStyling => 'Hair Styling';

  @override
  String get sectionHairTreatments => 'Hair Treatments';

  @override
  String get sectionHairCuts => 'Haircuts & Coloring';

  @override
  String get filterAll => 'All';

  @override
  String get sectionPiercing => 'Piercing';

  @override
  String get sectionPermanentMakeup => 'Permanent Makeup';

  @override
  String get noServices => 'No service in this category.';

  @override
  String get noBarbers => 'No stylist is available at this salon.';

  @override
  String get phoneInvalid => '8 digits, with or without +216';

  @override
  String get nameTooShort => 'Enter your name (at least 2 characters).';

  @override
  String get bookingNotFound => 'No booking for this code and phone number.';

  @override
  String get bookingCancelled => 'Booking cancelled.';

  @override
  String get notCancellable => 'This booking can no longer be cancelled.';

  @override
  String get summaryLabel => 'Summary';

  @override
  String priceAmount(String amount) {
    return '$amount TND';
  }

  @override
  String priceFrom(String price) {
    return 'From $price';
  }

  @override
  String pricePerPiece(String price) {
    return '$price / piece';
  }

  @override
  String get priceFromLabel => 'Starting price';

  @override
  String get pricePerPieceLabel => 'Price per piece';

  @override
  String durationMinutes(int count) {
    return '$count min';
  }

  @override
  String shareBooking(String code, String salon, String date, String time) {
    return 'Super Barber booking $code — $salon, $date at $time.';
  }

  @override
  String get calendarTitle => 'Halim Beauty Center';

  @override
  String calendarDetails(String code) {
    return 'Code $code';
  }

  @override
  String stepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String nextSlotValue(String date, String time) {
    return '$date · $time';
  }

  @override
  String get navToday => 'Today';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navAvailability => 'Hours';

  @override
  String get navProfile => 'Profile';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navTeam => 'Team';

  @override
  String get nextAppointment => 'Next appointment';

  @override
  String get noNextAppointment => 'No upcoming appointment';

  @override
  String get markDone => 'Done';

  @override
  String get markPending => 'Mark pending';

  @override
  String get statusPending => 'Pending';

  @override
  String get markNoShow => 'No-show';

  @override
  String get walkIn => 'Walk-in client';

  @override
  String get walkInHint => 'A visit added on the spot, inside your hours.';

  @override
  String get walkInSave => 'Add the visit';

  @override
  String get adminBookForClient => 'Appointment for a client';

  @override
  String get adminBookForClientHint =>
      'Choose the salon, stylist, time, and client.';

  @override
  String get adminBookSave => 'Create the appointment';

  @override
  String get adminBookCreated => 'Appointment created';

  @override
  String get adminClientSearch => 'Search for a client';

  @override
  String get noEmployeeHere => 'No active stylist at this salon.';

  @override
  String get save => 'Save';

  @override
  String get dayOffTitle => 'Days off';

  @override
  String get addDayOff => 'Add a day';

  @override
  String get delete => 'Delete';

  @override
  String get rangesOverlap => 'These ranges overlap.';

  @override
  String get rangeOrder => 'The end time must be after the start time.';

  @override
  String clientsCanBook(String hours) {
    return 'Clients can book: $hours';
  }

  @override
  String get nothingToBook => 'Clients cannot book on that day.';

  @override
  String get shiftHint =>
      'Clients can book only inside these hours, while the salon is open.';

  @override
  String get shiftFull => 'Full day';

  @override
  String get shiftSplit => 'With a break';

  @override
  String get copyWeek => 'Copy Monday';

  @override
  String get salonClosedDay => 'The salon is closed';

  @override
  String salonHoursLine(String hours) {
    return 'Salon $hours';
  }

  @override
  String get shiftOutside => 'Stay inside the salon hours.';

  @override
  String get dayOffTaken => 'This day is already off.';

  @override
  String get shiftMissing => 'Add a shift for each open day.';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get bookingDetail => 'Appointment';

  @override
  String get pendingTab => 'Pending';

  @override
  String get activeTab => 'Active';

  @override
  String get disabledTab => 'Disabled';

  @override
  String get approve => 'Approve';

  @override
  String get disable => 'Disable';

  @override
  String get reactivate => 'Reactivate';

  @override
  String get assignSalons => 'Salons';

  @override
  String get dashboardToday => 'Today';

  @override
  String get dashboardRevenue => 'Collected';

  @override
  String pendingBadge(int count) {
    return '$count pending';
  }

  @override
  String get editBooking => 'Edit';

  @override
  String get changeBarber => 'Stylist';

  @override
  String get reschedule => 'New time';

  @override
  String get addService => 'Add a service';

  @override
  String get serviceTakePhoto => 'Take a photo';

  @override
  String get editService => 'Edit service';

  @override
  String get nameFr => 'Name in French';

  @override
  String get nameEn => 'Name in English';

  @override
  String get nameAr => 'Name in Arabic';

  @override
  String get descriptionFr => 'Description in French';

  @override
  String get descriptionEn => 'Description in English';

  @override
  String get descriptionAr => 'Description in Arabic';

  @override
  String get priceLabel => 'Price';

  @override
  String get durationLabel => 'Duration';

  @override
  String get activeLabel => 'Active';

  @override
  String get editSalon => 'Edit salon';

  @override
  String get openingHours => 'Hours';

  @override
  String get hoursFrom => 'Opens';

  @override
  String get hoursTo => 'Closes';

  @override
  String get hoursOpenHint => 'The salon is open';

  @override
  String get hoursClosedHint => 'The salon is closed';

  @override
  String get closedDay => 'Closed';

  @override
  String get seeDetails => 'See details';

  @override
  String get hoursDetailsTitle => 'Hours details';

  @override
  String get todayLabel => 'Today';

  @override
  String openUntil(String time) {
    return 'Open until $time';
  }

  @override
  String opensAt(String time) {
    return 'Opens at $time';
  }

  @override
  String get closedToday => 'Closed today';

  @override
  String get weekSchedule => 'The week';

  @override
  String get confirmDelete => 'Delete this item?';

  @override
  String deleteCategory(String name) {
    return 'Remove $name and all of its services?';
  }

  @override
  String get confirmStatus => 'Confirm this change?';

  @override
  String get saved => 'Saved';

  @override
  String get errorInUse => 'This service is already in use.';

  @override
  String get errorForbidden => 'This action is not allowed.';

  @override
  String get noBookingsTitle => 'No appointments';

  @override
  String get noBookingsBody => 'Nothing for this period.';

  @override
  String get noTimeOff => 'No days off.';

  @override
  String get noEmployeesTitle => 'Nobody here';

  @override
  String get noEmployeesBody => 'No account in this tab.';

  @override
  String get allLabel => 'All';

  @override
  String get filterFrom => 'From';

  @override
  String get filterTo => 'To';

  @override
  String get employeeAvailability => 'Typical week';

  @override
  String get upcomingBookings => 'Upcoming';

  @override
  String get profileLocations => 'Salons';

  @override
  String get walkInCreated => 'Appointment added';

  @override
  String get addRange => 'Add a range';

  @override
  String get removeRange => 'Remove';

  @override
  String get enabledDay => 'Open for bookings';

  @override
  String get optionalPhone => 'Phone (optional)';

  @override
  String salonBookings(int count) {
    return '$count appointments';
  }

  @override
  String get servicesAdmin => 'Services';

  @override
  String get salonsAdmin => 'Salon';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get cityLabel => 'City';

  @override
  String get addressLabel => 'Address';

  @override
  String get roleClient => 'Client';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleClientHint => 'Create an account, then book';

  @override
  String get roleEmployeeHint => 'Day, calendar, and availability';

  @override
  String get roleAdminHint => 'Team, clients, and today\'s numbers';

  @override
  String get loginEmployee => 'Employee sign-in';

  @override
  String get loginAdmin => 'Administrator sign-in';

  @override
  String get backToHub => 'Back';

  @override
  String get switchProfile => 'Switch profile';

  @override
  String get switchProfileTitle => 'Switch profile?';

  @override
  String get switchProfileBody =>
      'You will leave this area. A signed-in account will be signed out.';

  @override
  String get goHome => 'Home';

  @override
  String get lastAccess => 'Last access';

  @override
  String get roleMismatch =>
      'This account belongs to another role. Opening your area.';

  @override
  String get roleGuest => 'Guest';

  @override
  String get preferencesTitle => 'Preferences';

  @override
  String get textSizeLabel => 'Text size';

  @override
  String get textSample => 'Aa';

  @override
  String get hapticsLabel => 'Vibration';

  @override
  String get accountTitle => 'Account';

  @override
  String get changePassword => 'Change password';

  @override
  String get comingSoonRow => 'Soon';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get mySalons => 'My salons';

  @override
  String get accessTitle => 'Profile and access';

  @override
  String get contactSalon => 'Contact the salon';

  @override
  String get privacy => 'Privacy';

  @override
  String get terms => 'Terms';

  @override
  String get legalUpdated => 'Last updated: 5 December 2026';

  @override
  String get privacyWhoTitle => 'Who we are';

  @override
  String get privacyWhoBody =>
      'Super Barber is the booking app for its salons. It is used to book a visit. Payment is made at the salon.';

  @override
  String get privacyDataTitle => 'What we keep';

  @override
  String get privacyDataBody =>
      'Name, email, phone, password, address, place link, chosen language, and each booking: salon, barber, service, date, and time.';

  @override
  String get privacyUseTitle => 'Why';

  @override
  String get privacyUseBody =>
      'To create the account, confirm the visit, show the salon on the map, and let the salon reach you.';

  @override
  String get privacyShareTitle => 'Who can see it';

  @override
  String get privacyShareBody =>
      'The salon and the chosen barber see your name, phone, and booking. Google or Apple only passes the identity needed to open the account. No bank card is stored.';

  @override
  String get privacyKeepTitle => 'How long';

  @override
  String get privacyKeepBody =>
      'The account and bookings stay while the account exists, so the salon can keep its history.';

  @override
  String get privacyRightsTitle => 'Your choices';

  @override
  String get privacyRightsBody =>
      'You can ask the salon to correct or delete your account, using the phone number shown in the app.';

  @override
  String get termsServiceTitle => 'The service';

  @override
  String get termsServiceBody =>
      'The app lets you book a place at a Super Barber salon.';

  @override
  String get termsAccountTitle => 'The account';

  @override
  String get termsAccountBody =>
      'The name and phone must be accurate, so the salon can confirm the visit.';

  @override
  String get termsBookingTitle => 'The booking';

  @override
  String get termsBookingBody =>
      'A confirmed time is held for you. A time already saved cannot be chosen again for the same barber. Arrive at the chosen time.';

  @override
  String get termsPayTitle => 'Payment';

  @override
  String get termsPayBody =>
      'The price shown is paid at the salon. The app does not take payment.';

  @override
  String get termsCancelTitle => 'Cancellation';

  @override
  String get termsCancelBody =>
      'A booking can be cancelled in the app until 3 hours before the chosen time.';

  @override
  String get termsChangesTitle => 'Changes';

  @override
  String get termsChangesBody =>
      'The salon may change its hours, prices, and services. The version shown when you book applies to that visit.';

  @override
  String get versionLabel => 'Version';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get adminShortcuts => 'Shortcuts';

  @override
  String get directions => 'Directions';

  @override
  String get closeFlow => 'Close';

  @override
  String get phonePrefix => '+216';

  @override
  String get exitTitle => 'Leave the app?';

  @override
  String get exitBody => 'Super Barber will close.';

  @override
  String get exitAction => 'Leave';

  @override
  String get chartTitle => 'Last 7 days';

  @override
  String get guestName => 'Guest';

  @override
  String get demoVersionLabel => 'Test version';

  @override
  String get serverUnreachableTitle => 'Server unreachable';

  @override
  String get apiConfigTitle => 'Missing configuration';

  @override
  String get apiConfigBody =>
      'This version has no server address. Rebuild the app with API_URL.';

  @override
  String get bookNow => 'Book now';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get chooseBarber => 'Choose the stylist';

  @override
  String get barberChosen => 'Your stylist';

  @override
  String get chooseTime => 'Choose the time';

  @override
  String get yourDetails => 'Your details';

  @override
  String get confirmReservation => 'Confirm the booking';

  @override
  String get servicesCountLabel => 'Services';

  @override
  String get changeSalon => 'Change';

  @override
  String get chooseSalon => 'Choose a salon';

  @override
  String get dayLabel => 'Day';

  @override
  String get timeLabel => 'Time';

  @override
  String get newBooking => 'New booking';

  @override
  String get arriveEarly => 'Please arrive 5 minutes early.';

  @override
  String get historyEmptyTitle => 'No booking here';

  @override
  String get historyEmptyBody => 'After a booking, it appears on this device.';

  @override
  String get findWithCode => 'Find with a code';

  @override
  String get clientLabel => 'Client';

  @override
  String get dateLabel => 'Date';

  @override
  String get barberLabel => 'Stylist';

  @override
  String get barbersTitle => 'Our stylists';

  @override
  String get toPayLabel => 'To pay';

  @override
  String get codeLabel => 'Code';

  @override
  String get navDashShort => 'Board';

  @override
  String get navBookShort => 'Diary';

  @override
  String get navTeamShort => 'Team';

  @override
  String get navClientsShort => 'Clients';

  @override
  String get navSetShort => 'Settings';

  @override
  String get clientsTitle => 'Clients';

  @override
  String get recentClients => 'Recent clients';

  @override
  String get viewAll => 'View all';

  @override
  String get barberOnDuty => 'On duty';

  @override
  String get barberOff => 'Off';

  @override
  String lastVisit(String date) {
    return 'Last visit $date';
  }

  @override
  String get noVisitYet => 'No visit yet';

  @override
  String get addEmployee => 'Add an employee';

  @override
  String get addClient => 'Add a client';

  @override
  String get professionLabel => 'Profession (optional)';

  @override
  String get noClientsTitle => 'No clients';

  @override
  String get noClientsBody => 'Add a client with a name and phone number.';

  @override
  String get clientAdded => 'Client added';

  @override
  String get employeeAdded => 'Employee added';

  @override
  String get errorPhoneTaken => 'This number is already saved.';

  @override
  String get errorAccountInUse => 'This account has appointments.';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get mapLinkLabel => 'Google Maps or Apple Maps link';

  @override
  String get mapLinkHint => 'Or paste the place link';

  @override
  String get pickOnMap => 'Choose on the map';

  @override
  String get useThisPlace => 'Use this place';

  @override
  String get mapLinkAdded => 'Place link added.';

  @override
  String get mapLinkPasteHint =>
      'In the map, share the place and copy the link.';

  @override
  String get mapOpenFailed => 'Could not open the map.';

  @override
  String get mapLinkInvalid => 'Use a Google Maps or Apple Maps link.';

  @override
  String get facebookLabel => 'Facebook (optional)';

  @override
  String get instagramLabel => 'Instagram (optional)';

  @override
  String get tiktokLabel => 'TikTok (optional)';

  @override
  String get freeSlot => 'Free';

  @override
  String get reservedSlot => 'Reserved';

  @override
  String get openScheduleHint =>
      'Choose a free time. Reserved times cannot be selected.';

  @override
  String visitBusyHint(int minutes) {
    return 'This visit takes $minutes min. The barber stays busy until it ends, so another client cannot take that time.';
  }

  @override
  String get acceptBooking => 'Accept';

  @override
  String get bookingOpen => 'Waiting for a barber';

  @override
  String get errorAlreadyAccepted =>
      'A barber already accepted this appointment.';

  @override
  String get openMap => 'Open the map';

  @override
  String get editClient => 'Edit client';

  @override
  String get editEmployee => 'Edit employee';

  @override
  String get deleteClientTitle => 'Delete this client?';

  @override
  String get deleteEmployeeTitle => 'Delete this employee?';

  @override
  String get passwordOptional => 'New password (optional)';

  @override
  String get chartEmpty => 'No bookings in these 7 days.';

  @override
  String get chartRange => '7 days';

  @override
  String get continueGoogle => 'Continue with Google';

  @override
  String get continueApple => 'Continue with Apple';

  @override
  String get socialHint => 'Sign in to stay on this device.';

  @override
  String get errorSocialUnavailable => 'This sign-in is not configured yet.';

  @override
  String get errorEmailRequired =>
      'The account did not provide an email address.';

  @override
  String get snackSuccessTitle => 'Done';

  @override
  String get snackFailureTitle => 'Error';

  @override
  String get snackWarningTitle => 'Check this';

  @override
  String get snackInfoTitle => 'Note';

  @override
  String get joinTitle => 'Create your account';

  @override
  String get joinHint => 'Name, email, and phone to book.';

  @override
  String get passwordMismatch => 'The passwords do not match.';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get joinOr => 'or';

  @override
  String get joinSubmit => 'Continue';

  @override
  String get salonReach => 'The salon';

  @override
  String get messageWhatsapp => 'WhatsApp';

  @override
  String get followFacebook => 'Facebook';

  @override
  String get followInstagram => 'Instagram';

  @override
  String get followTiktok => 'TikTok';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get mapApple => 'Apple Maps';

  @override
  String get mapLinkWaiting => 'The place appears on the map.';

  @override
  String get openItinerary => 'Directions';

  @override
  String get mapSearchHint => 'Search for a place...';

  @override
  String get mapNoResults => 'No place found.';

  @override
  String get mapCredit => '© Esri, OpenStreetMap';

  @override
  String get mapRecenter => 'Recenter';

  @override
  String get ordersToday => 'Today\'s orders';

  @override
  String get seeAllOrders => 'All orders';

  @override
  String get orderStatus => 'Status';

  @override
  String get mapMyPosition => 'My position';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String get mapStyleTitle => 'Map style';

  @override
  String get mapStyleStreet => 'Streets';

  @override
  String get mapStyleSatellite => 'Satellite';

  @override
  String get mapCreditSatellite => '© Esri';

  @override
  String get mapTapHint => 'Tap the map to place the pin.';

  @override
  String get mapLookingUp => 'Looking up this place…';

  @override
  String get locationExplainTitle => 'Phone location';

  @override
  String get locationExplainBody =>
      'Super Barber uses this phone\'s location to center the map on you.';

  @override
  String get locationOffTitle => 'Location is off';

  @override
  String get locationOffBody =>
      'Turn on location in the phone settings, then come back to the map.';

  @override
  String get locationBlockedTitle => 'Location is blocked';

  @override
  String get locationBlockedBody =>
      'Allow location for Super Barber in the phone settings.';

  @override
  String get locationFailed => 'Could not read your position.';

  @override
  String get locationDenied => 'Location was not allowed.';

  @override
  String get reviewBooking => 'Review';

  @override
  String bookedAs(String name) {
    return 'In the name of $name';
  }

  @override
  String get pullToRefresh => 'Pull to refresh';

  @override
  String get walletTitle => 'Wallet';

  @override
  String get walletBenefit => 'Benefit';

  @override
  String get walletHint => 'Finished visits, collected at the salon.';

  @override
  String get walletWeek => 'This week';

  @override
  String get walletMonth => 'This month';

  @override
  String get walletPickDate => 'Choose a date';

  @override
  String get walletVisits => 'Visits';

  @override
  String get walletAverage => 'Average ticket';

  @override
  String get walletBySalon => 'By salon';

  @override
  String get walletByBarber => 'By barber';

  @override
  String get walletDetails => 'Details';

  @override
  String get walletEmpty => 'No benefit';

  @override
  String get walletEmptyBody =>
      'Finished visits from this period show up here.';

  @override
  String walletVisitCount(int count) {
    return '$count visits';
  }

  @override
  String get loginHeadlineTop => 'WELCOME';

  @override
  String get loginHeadlineBottom => 'BACK';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordBody =>
      'Ask an administrator to reset your password.';

  @override
  String get authGranted => 'Authentication granted.';

  @override
  String get authDenied => 'Authentication denied.';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatOpenWithBarber => 'Message my stylist';

  @override
  String get chatOpenWithClient => 'Message the client';

  @override
  String get chatEmpty => 'No messages yet. Write the first one!';

  @override
  String get chatInputHint => 'Your message…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatEmoji => 'Emoji';

  @override
  String get chatAttach => 'Attach a document';

  @override
  String get chatRecord => 'Record a voice message';

  @override
  String get chatRecording => 'Recording…';

  @override
  String chatRecordingTimed(String time) {
    return 'Recording $time';
  }

  @override
  String get chatCancelRecording => 'Cancel recording';

  @override
  String get chatSendVoice => 'Send voice message';

  @override
  String get chatVoiceMessage => 'Voice message';

  @override
  String get chatPlay => 'Play';

  @override
  String get chatPause => 'Pause';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get chatVoice => 'Voice message';

  @override
  String get chatCameraDenied => 'Allow the camera to send a photo.';

  @override
  String get chatMicDenied => 'Allow the microphone to send a voice message.';

  @override
  String get chatRecordFailed =>
      'Voice recording isn\'t available on this device.';

  @override
  String get chatOpenFileFailed => 'This file can\'t be opened on this device.';

  @override
  String get chatDownload => 'Download';

  @override
  String get chatUploading => 'Sending…';

  @override
  String get chatMediaFailed => 'The message could not be sent.';

  @override
  String get errorFileTooLarge => 'The file is larger than 10 MB.';

  @override
  String get errorFileType => 'This file type isn\'t accepted.';

  @override
  String get navMessages => 'Messages';

  @override
  String get adminMessagesEmpty => 'No messages between clients and staff yet.';

  @override
  String get conversationsEmptyTitle => 'No conversations';

  @override
  String get conversationsEmptyStaff =>
      'Messages from your clients will appear here.';

  @override
  String get conversationsEmptyClient =>
      'Message your stylist from your booking and the chat will appear here.';

  @override
  String unreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }
}
