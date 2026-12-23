import 'package:flutter/widgets.dart';
import 'package:open_statale/features/course_info/course_info_screen.dart';
import 'package:open_statale/features/curriculum/curriculum_screen.dart';
import 'package:open_statale/features/events/events_screen.dart';
import 'package:open_statale/features/exam_sessions/degree_exams_screen.dart';
import 'package:open_statale/features/exam_sessions/exam_results_screen.dart';
import 'package:open_statale/features/exam_sessions/exam_sessions_screen.dart';
import 'package:open_statale/features/exam_sessions/plan_exams_screen.dart';
import 'package:open_statale/features/exam_sessions/receipt_screen.dart';
import 'package:open_statale/features/exam_sessions/registrations_screen.dart';
import 'package:open_statale/features/fees/fees_screen.dart';
import 'package:open_statale/features/library/library_pdf_screen.dart';
import 'package:open_statale/features/library/library_reservation_screen.dart';
import 'package:open_statale/features/library/library_reservations_screen.dart';
import 'package:open_statale/features/library/library_room_screen.dart';
import 'package:open_statale/features/notices/notice_detail_screen.dart';
import 'package:open_statale/features/notices/notices_screen.dart';
import 'package:open_statale/features/profile/personal_data_screen.dart';
import 'package:open_statale/features/profile/profile_screen.dart';
import 'package:open_statale/features/services/services_screen.dart';
import 'package:open_statale/features/shell/main_shell.dart';
import 'package:open_statale/features/splash/splash_screen.dart';
import 'package:open_statale/features/statistics/statistics_screen.dart';
import 'package:open_statale/features/timetable/lesson_screen.dart';
import 'package:open_statale/features/timetable/timetable_courses_screen.dart';
import 'package:open_statale/features/transcript/transcript_screen.dart';

final Map<String, WidgetBuilder> routes = {
  '/splash': (context) => const SplashScreen(),
  '/main': (context) => const MainShell(),
  '/profile': (context) => const ProfileScreen(),
  '/personal-data': (context) => const PersonalDataScreen(),
  '/services': (context) => const ServicesScreen(),
  '/curriculum': (context) => const CurriculumScreen(),
  '/transcript': (context) => const TranscriptScreen(),
  '/statistics': (context) => const StatisticsScreen(),
  '/fees': (context) => const FeesScreen(),
  '/notices': (context) => const NoticesScreen(),
  '/notice': (context) => const NoticeDetailScreen(),
  '/events': (context) => const EventsScreen(),
  '/plan-exams': (context) => const PlanExamsScreen(),
  '/degree-exams': (context) => const DegreeExamsScreen(),
  '/exam-sessions': (context) => const ExamSessionsScreen(),
  '/exam-results': (context) => const ExamResultsScreen(),
  '/registrations': (context) => const RegistrationsScreen(),
  '/receipt': (context) => const ReceiptScreen(),
  '/library-room': (context) => const LibraryRoomScreen(),
  '/library-reservations': (context) => const LibraryReservationsScreen(),
  '/library-reservation': (context) => const LibraryReservationScreen(),
  '/library-reservation-pdf': (context) => const LibraryPdfScreen(),
  '/lesson': (context) => const LessonScreen(),
  '/timetable-courses': (context) => const TimetableCoursesScreen(),
  '/course-info': (context) => const CourseInfoScreen(),
};
