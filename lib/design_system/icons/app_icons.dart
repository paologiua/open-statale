import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Every icon of the app, by meaning. All of them come from Phosphor:
/// regular by default, fill for the selected state, bold for arrows.
abstract final class AppIcons {
  // Navigation
  static const IconData home = PhosphorIconsRegular.house;
  static const IconData homeActive = PhosphorIconsFill.house;
  static const IconData career = PhosphorIconsRegular.graduationCap;
  static const IconData careerActive = PhosphorIconsFill.graduationCap;
  static const IconData library = PhosphorIconsRegular.books;
  static const IconData favorite = PhosphorIconsRegular.star;
  static const IconData favoriteActive = PhosphorIconsFill.star;
  static const IconData libraryActive = PhosphorIconsFill.books;
  static const IconData timetable = PhosphorIconsRegular.calendarBlank;
  static const IconData timetableActive = PhosphorIconsFill.calendarBlank;
  static const IconData profile = PhosphorIconsRegular.user;
  static const IconData back = PhosphorIconsBold.caretLeft;
  static const IconData chevronRight = PhosphorIconsBold.caretRight;
  static const IconData chevronLeft = PhosphorIconsBold.caretLeft;
  static const IconData chevronDown = PhosphorIconsBold.caretDown;
  static const IconData chevronUp = PhosphorIconsBold.caretUp;

  // Content
  static const IconData personalData = PhosphorIconsRegular.identificationCard;
  static const IconData curriculum = PhosphorIconsRegular.bookOpen;
  static const IconData exam = PhosphorIconsRegular.listChecks;
  static const IconData goals = PhosphorIconsRegular.target;
  static const IconData award = PhosphorIconsRegular.medal;
  static const IconData calendar = PhosphorIconsRegular.calendarCheck;
  static const IconData school = PhosphorIconsRegular.buildings;
  static const IconData mail = PhosphorIconsRegular.envelopeSimple;
  static const IconData phone = PhosphorIconsRegular.phone;
  static const IconData place = PhosphorIconsRegular.mapPin;
  static const IconData user = PhosphorIconsRegular.user;
  static const IconData lock = PhosphorIconsRegular.lockSimple;
  static const IconData faceId = PhosphorIconsRegular.scanSmiley;
  static const IconData fingerprint = PhosphorIconsRegular.fingerprint;
  static const IconData love = PhosphorIconsFill.heart;
  static const IconData flag = PhosphorIconsRegular.flag;
  static const IconData fees = PhosphorIconsRegular.wallet;
  static const IconData notice = PhosphorIconsRegular.megaphone;
  static const IconData alert = PhosphorIconsRegular.bell;
  static const IconData alertActive = PhosphorIconsFill.bell;
  static const IconData event = PhosphorIconsRegular.flask;
  static const IconData examSessions = PhosphorIconsRegular.notePencil;
  static const IconData week = PhosphorIconsRegular.calendarDots;
  static const IconData time = PhosphorIconsRegular.clock;
  static const IconData badge = PhosphorIconsRegular.creditCard;
  static const IconData pdf = PhosphorIconsRegular.filePdf;
  static const IconData link = PhosphorIconsRegular.arrowSquareOut;
  static const IconData share = PhosphorIconsRegular.export;
  static const IconData qrCode = PhosphorIconsRegular.qrCode;
  static const IconData seat = PhosphorIconsRegular.armchair;
  static const IconData freeAccess = PhosphorIconsRegular.doorOpen;
  static const IconData closed = PhosphorIconsRegular.lock;
  static const IconData addToCalendar = PhosphorIconsRegular.calendarPlus;
  static const IconData cancel = PhosphorIconsRegular.xCircle;
  static const IconData search = PhosphorIconsRegular.magnifyingGlass;
  static const IconData catalog = PhosphorIconsRegular.bookBookmark;
  static const IconData help = PhosphorIconsRegular.question;
  static const IconData add = PhosphorIconsRegular.plusCircle;
  static const IconData added = PhosphorIconsFill.checkCircle;
  static const IconData remove = PhosphorIconsRegular.trash;
  static const IconData teacher = PhosphorIconsRegular.chalkboardTeacher;
  static const IconData online = PhosphorIconsRegular.broadcast;
  static const IconData note = PhosphorIconsRegular.note;
  static const IconData courseInfo = PhosphorIconsRegular.info;
  static const IconData teachingSite = PhosphorIconsRegular.bookOpenText;
  static const IconData telegram = PhosphorIconsRegular.telegramLogo;
  static const IconData website = PhosphorIconsRegular.globe;
  static const IconData language = PhosphorIconsRegular.translate;
  static const IconData services = PhosphorIconsRegular.squaresFour;
  static const IconData assistance = PhosphorIconsRegular.headset;
  static const IconData selfCertification = PhosphorIconsRegular.fileText;
  static const IconData certificate = PhosphorIconsRegular.sealCheck;
  static const IconData grants = PhosphorIconsRegular.handCoins;
  static const IconData healthCare = PhosphorIconsRegular.heartbeat;
  static const IconData studentJobs = PhosphorIconsRegular.usersThree;
  static const IconData abroad = PhosphorIconsRegular.airplaneTilt;
  static const IconData jobs = PhosphorIconsRegular.briefcase;
  static const IconData companies = PhosphorIconsRegular.buildingOffice;

  // Actions and states
  static const IconData theme = PhosphorIconsRegular.circleHalf;
  static const IconData logout = PhosphorIconsRegular.signOut;
  static const IconData check = PhosphorIconsBold.check;
  static const IconData none = PhosphorIconsBold.minus;
  static const IconData copy = PhosphorIconsRegular.copy;
  static const IconData refresh = PhosphorIconsRegular.arrowClockwise;
  static const IconData error = PhosphorIconsRegular.warningCircle;
  static const IconData report = PhosphorIconsRegular.bug;

  // Two-tone, large on a card of their own
  static const AppDuotoneIcon results = PhosphorIconsDuotone.listChecks;
  static const AppDuotoneIcon alertRinging = PhosphorIconsDuotone.bellRinging;
  static const AppDuotoneIcon retake =
      PhosphorIconsDuotone.arrowCounterClockwise;

  /// The icons forui draws inside its own widgets, also from Phosphor.
  static const FIcons forui = FIcons(
    arrowLeft: FIcon(PhosphorIconsRegular.arrowLeft),
    calendar: FIcon(PhosphorIconsRegular.calendarBlank),
    check: FIcon(PhosphorIconsBold.check),
    chevronDown: FIcon(PhosphorIconsBold.caretDown),
    chevronLeft: FIcon(PhosphorIconsBold.caretLeft),
    chevronRight: FIcon(PhosphorIconsBold.caretRight),
    chevronUp: FIcon(PhosphorIconsBold.caretUp),
    chevronsUpDown: FIcon(PhosphorIconsBold.caretUpDown),
    circleAlert: FIcon(PhosphorIconsRegular.warningCircle),
    clock4: FIcon(PhosphorIconsRegular.clock),
    ellipsis: FIcon(PhosphorIconsRegular.dotsThree),
    error: FIcon(PhosphorIconsRegular.warningCircle),
    eye: FIcon(PhosphorIconsRegular.eye),
    eyeClosed: FIcon(PhosphorIconsRegular.eyeSlash),
    gripHorizontal: FIcon(PhosphorIconsRegular.dotsSix),
    gripVertical: FIcon(PhosphorIconsRegular.dotsSixVertical),
    loader: FIcon(PhosphorIconsRegular.spinner),
    loaderCircle: FIcon(PhosphorIconsRegular.circleNotch),
    loaderPinwheel: FIcon(PhosphorIconsRegular.spinnerGap),
    search: FIcon(PhosphorIconsRegular.magnifyingGlass),
    userRound: FIcon(PhosphorIconsRegular.user),
    x: FIcon(PhosphorIconsRegular.x),
  );
}

/// A two-tone icon: black lines over a soft fill. Drawn by `AppIcon.duotone`.
typedef AppDuotoneIcon = PhosphorDuotoneIconData;

/// The icons of the subjects, always two-tone. `courseIcon` picks one.
abstract final class SubjectIcons {
  static const AppDuotoneIcon generic = PhosphorIconsDuotone.bookOpenText;
  static const AppDuotoneIcon algorithms = PhosphorIconsDuotone.treeStructure;
  static const AppDuotoneIcon databases = PhosphorIconsDuotone.database;
  static const AppDuotoneIcon networks = PhosphorIconsDuotone.graph;
  static const AppDuotoneIcon programming = PhosphorIconsDuotone.code;
  static const AppDuotoneIcon systems = PhosphorIconsDuotone.cpu;
  static const AppDuotoneIcon computing = PhosphorIconsDuotone.desktop;
  static const AppDuotoneIcon security = PhosphorIconsDuotone.shieldCheck;
  static const AppDuotoneIcon intelligence = PhosphorIconsDuotone.robot;
  static const AppDuotoneIcon games = PhosphorIconsDuotone.gameController;
  static const AppDuotoneIcon vision = PhosphorIconsDuotone.camera;
  static const AppDuotoneIcon maths = PhosphorIconsDuotone.mathOperations;
  static const AppDuotoneIcon statistics = PhosphorIconsDuotone.chartLine;
  static const AppDuotoneIcon physics = PhosphorIconsDuotone.atom;
  static const AppDuotoneIcon chemistry = PhosphorIconsDuotone.testTube;
  static const AppDuotoneIcon biology = PhosphorIconsDuotone.dna;
  static const AppDuotoneIcon plants = PhosphorIconsDuotone.plant;
  static const AppDuotoneIcon animals = PhosphorIconsDuotone.pawPrint;
  static const AppDuotoneIcon earth = PhosphorIconsDuotone.mountains;
  static const AppDuotoneIcon medicine = PhosphorIconsDuotone.stethoscope;
  static const AppDuotoneIcon drugs = PhosphorIconsDuotone.pill;
  static const AppDuotoneIcon law = PhosphorIconsDuotone.scales;
  static const AppDuotoneIcon economics = PhosphorIconsDuotone.coins;
  static const AppDuotoneIcon history = PhosphorIconsDuotone.bank;
  static const AppDuotoneIcon thought = PhosphorIconsDuotone.brain;
  static const AppDuotoneIcon languages = PhosphorIconsDuotone.translate;
  static const AppDuotoneIcon geography =
      PhosphorIconsDuotone.globeHemisphereWest;
  static const AppDuotoneIcon art = PhosphorIconsDuotone.palette;
  static const AppDuotoneIcon music = PhosphorIconsDuotone.musicNotes;
}
