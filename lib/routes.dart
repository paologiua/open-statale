import 'package:flutter/widgets.dart';
import 'package:open_statale/features/course_info/course_info_screen.dart';
import 'package:open_statale/features/exam_sessions/exam_sessions_screen.dart';
import 'package:open_statale/features/exam_sessions/other_exams_screen.dart';
import 'package:open_statale/features/exam_sessions/receipt_screen.dart';
import 'package:open_statale/features/exam_sessions/registrations_screen.dart';
import 'package:open_statale/features/library/library_pdf_screen.dart';
import 'package:open_statale/features/library/library_reservation_screen.dart';
import 'package:open_statale/features/library/library_room_screen.dart';
import 'package:open_statale/features/notices/notice_detail_screen.dart';
import 'package:open_statale/features/profile/profile_screen.dart';
import 'package:open_statale/features/report/report_screen.dart';
import 'package:open_statale/features/shell/main_shell.dart';
import 'package:open_statale/features/splash/splash_screen.dart';
import 'package:open_statale/features/timetable/lesson_screen.dart';

final Map<String, WidgetBuilder> routes = {
  '/splash': (context) => const SplashScreen(),
  '/main': (context) => const MainShell(),
  '/profile': (context) => const ProfileScreen(),
  '/fees': (context) => const ProfileScreen(initial: ProfileSection.fees),
  '/notice': (context) => const NoticeDetailScreen(),
  '/exam-sessions': (context) => const ExamSessionsScreen(),
  '/other-exams': (context) => const OtherExamsScreen(),
  '/registrations': (context) => const RegistrationsScreen(),
  '/receipt': (context) => const ReceiptScreen(),
  '/library-room': (context) => const LibraryRoomScreen(),
  '/library-reservation': (context) => const LibraryReservationScreen(),
  '/library-reservation-pdf': (context) => const LibraryPdfScreen(),
  '/lesson': (context) => const LessonScreen(),
  '/course-info': (context) => const CourseInfoScreen(),
  '/report': (context) => const ReportScreen(),
};
