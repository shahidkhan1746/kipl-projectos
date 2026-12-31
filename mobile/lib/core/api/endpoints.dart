// API Endpoints for KIPL ProjectOS Mobile App

class ApiEndpoints {
  // Public liveness probe used to wake the free-tier API before login.
  static const String health = '/health';

  // Authentication
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // HR & Attendance
  static const String attendance = '/hr/attendance';
  static const String bulkAttendance = '/hr/attendance/bulk';
  static const String employees = '/hr/employees';
  static const String myEmployee = '/hr/me/employee';
  static const String teamDirectory = '/hr/team-directory';

  // Site Diary & Operations
  static const String diary = '/diary';

  // Tasks
  static const String tasks = '/tasks-board';

  // Fleet & Machinery
  static const String fleet = '/fleet';

  // Diesel register: stock, issues to machines, purchases.
  static const String fuel = '/fuel';
  static const String fuelEntries = '/fuel/entries';
  static const String fuelReportLink = '/fuel/report/link';
  // Payments to the pump, and their bank receipts (managers and accounts).
  static const String fuelPayments = '/fuel/payments';
  static const String fuelPaymentUpload = '/fuel/payments/upload';

  // Quality: photos for inspections and NCRs (open to the QA engineer, which
  // /diary/upload is not), and the concrete cube register.
  static const String qaUpload = '/qa/upload';
  static const String qaCubeTests = '/qa/cube-tests';
  /// The site lab's CTM and its calibrations.
  static const String qaEquipment = '/qa/equipment';

  // Projects
  static const String projects = '/projects';

  // Schedule — the same payload the web dashboard's hero card reads.
  // JwtAuthGuard only, no role guard, so field staff can read it too.
  static const String wbsDashboard = '/wbs/dashboard';

  // Project Updates & Milestones feed
  static const String projectUpdates = '/project-updates';
}
