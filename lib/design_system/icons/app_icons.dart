import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:remixicon/remixicon.dart';

/// Every icon of the app, by meaning. All of them come from Remix Icons:
/// use `_line` by default and `_fill` for the selected state.
abstract final class AppIcons {
  // Navigation
  static const IconData home = RemixIcons.home_5_line;
  static const IconData homeActive = RemixIcons.home_5_fill;
  static const IconData career = RemixIcons.graduation_cap_line;
  static const IconData careerActive = RemixIcons.graduation_cap_fill;
  static const IconData library = RemixIcons.book_shelf_line;
  static const IconData favorite = RemixIcons.star_line;
  static const IconData favoriteActive = RemixIcons.star_fill;
  static const IconData libraryActive = RemixIcons.book_shelf_fill;
  static const IconData timetable = RemixIcons.calendar_2_line;
  static const IconData timetableActive = RemixIcons.calendar_2_fill;
  static const IconData profile = RemixIcons.user_3_line;
  static const IconData profileActive = RemixIcons.user_3_fill;
  static const IconData back = RemixIcons.arrow_left_s_line;
  static const IconData chevronRight = RemixIcons.arrow_right_s_line;
  static const IconData chevronLeft = RemixIcons.arrow_left_s_line;

  // Content
  static const IconData personalData = RemixIcons.id_card_line;
  static const IconData curriculum = RemixIcons.book_open_line;
  static const IconData exam = RemixIcons.file_list_3_line;
  static const IconData average = RemixIcons.bar_chart_2_line;
  static const IconData credits = RemixIcons.pie_chart_line;
  static const IconData award = RemixIcons.award_line;
  static const IconData trophy = RemixIcons.trophy_line;
  static const IconData calendar = RemixIcons.calendar_check_line;
  static const IconData school = RemixIcons.school_line;
  static const IconData mail = RemixIcons.mail_line;
  static const IconData phone = RemixIcons.phone_line;
  static const IconData place = RemixIcons.map_pin_line;
  static const IconData user = RemixIcons.user_line;
  static const IconData lock = RemixIcons.lock_2_line;
  static const IconData sparkle = RemixIcons.sparkling_2_fill;
  static const IconData flag = RemixIcons.flag_line;
  static const IconData fees = RemixIcons.wallet_3_line;
  static const IconData notice = RemixIcons.megaphone_line;
  static const IconData event = RemixIcons.flask_line;
  static const IconData booking = RemixIcons.calendar_event_line;
  static const IconData examSessions = RemixIcons.calendar_todo_line;
  static const IconData time = RemixIcons.time_line;
  static const IconData badge = RemixIcons.bank_card_line;
  static const IconData alert = RemixIcons.alarm_warning_line;
  static const IconData pdf = RemixIcons.file_pdf_2_line;
  static const IconData link = RemixIcons.external_link_line;
  static const IconData share = RemixIcons.share_line;
  static const IconData qrCode = RemixIcons.qr_code_line;
  static const IconData seat = RemixIcons.armchair_line;
  static const IconData freeAccess = RemixIcons.door_open_line;
  static const IconData closed = RemixIcons.lock_line;
  static const IconData addToCalendar = RemixIcons.calendar_schedule_line;
  static const IconData cancel = RemixIcons.close_circle_line;
  static const IconData search = RemixIcons.search_line;
  static const IconData catalog = RemixIcons.book_marked_line;
  static const IconData help = RemixIcons.question_answer_line;
  static const IconData add = RemixIcons.add_circle_line;
  static const IconData added = RemixIcons.checkbox_circle_fill;
  static const IconData remove = RemixIcons.delete_bin_line;
  static const IconData settings = RemixIcons.settings_3_line;
  static const IconData teacher = RemixIcons.user_star_line;
  static const IconData room = RemixIcons.door_line;
  static const IconData online = RemixIcons.live_line;
  static const IconData note = RemixIcons.sticky_note_line;
  static const IconData courseInfo = RemixIcons.information_line;
  static const IconData teachingSite = RemixIcons.book_read_line;
  static const IconData telegram = RemixIcons.telegram_line;
  static const IconData website = RemixIcons.global_line;
  static const IconData editions = RemixIcons.stack_line;
  static const IconData services = RemixIcons.apps_2_line;
  static const IconData assistance = RemixIcons.customer_service_2_line;
  static const IconData selfCertification = RemixIcons.file_text_line;
  static const IconData certificate = RemixIcons.verified_badge_line;
  static const IconData grants = RemixIcons.hand_coin_line;
  static const IconData healthCare = RemixIcons.heart_pulse_line;
  static const IconData studentJobs = RemixIcons.team_line;
  static const IconData abroad = RemixIcons.plane_line;
  static const IconData jobs = RemixIcons.briefcase_line;
  static const IconData companies = RemixIcons.briefcase_4_line;

  // Actions and states
  static const IconData logout = RemixIcons.logout_box_r_line;
  static const IconData refresh = RemixIcons.refresh_line;
  static const IconData offline = RemixIcons.wifi_off_line;
  static const IconData error = RemixIcons.error_warning_line;
  static const IconData empty = RemixIcons.emotion_happy_line;

  /// The icons forui draws inside its own widgets, also from Remix Icons.
  static const FIcons forui = FIcons(
    arrowLeft: FIcon(RemixIcons.arrow_left_line),
    calendar: FIcon(RemixIcons.calendar_line),
    check: FIcon(RemixIcons.check_line),
    chevronDown: FIcon(RemixIcons.arrow_down_s_line),
    chevronLeft: FIcon(RemixIcons.arrow_left_s_line),
    chevronRight: FIcon(RemixIcons.arrow_right_s_line),
    chevronUp: FIcon(RemixIcons.arrow_up_s_line),
    chevronsUpDown: FIcon(RemixIcons.expand_up_down_line),
    circleAlert: FIcon(RemixIcons.error_warning_line),
    clock4: FIcon(RemixIcons.time_line),
    ellipsis: FIcon(RemixIcons.more_line),
    error: FIcon(RemixIcons.error_warning_line),
    eye: FIcon(RemixIcons.eye_line),
    eyeClosed: FIcon(RemixIcons.eye_off_line),
    gripHorizontal: FIcon(RemixIcons.draggable),
    gripVertical: FIcon(RemixIcons.draggable),
    loader: FIcon(RemixIcons.loader_4_line),
    loaderCircle: FIcon(RemixIcons.loader_2_line),
    loaderPinwheel: FIcon(RemixIcons.loader_5_line),
    search: FIcon(RemixIcons.search_line),
    userRound: FIcon(RemixIcons.user_line),
    x: FIcon(RemixIcons.close_line),
  );
}
