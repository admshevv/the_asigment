import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'auth.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const StudentApp());
}

// =====================================================
// DATA  (edit these to match your real info)
// =====================================================
class Student {
  final String name, email, id, university, campus, department;
  const Student({
    required this.name,
    required this.email,
    required this.id,
    required this.university,
    required this.campus,
    required this.department,
  });
}

Student student = const Student(
  name: 'SHEVV',
  email: '',
  id: 'EAU-2026-001',
  university: 'East Africa University',
  campus: 'Garowe Campus',
  department: 'Computer Science',
);

class Announcement {
  final String title, body, tag, date;
  const Announcement({
    required this.title,
    required this.body,
    required this.tag,
    required this.date,
  });
}

const announcements = [
  Announcement(
    title: 'Final exam timetable released',
    body: 'The final exam timetable for this semester is now available at the registrar office. Check your exam dates and rooms, and report any clash before the end of the week.',
    tag: 'Exams',
    date: '1 Dec 2026',
  ),
  Announcement(
    title: 'Tuition payment deadline',
    body: 'All outstanding tuition balances must be cleared before exams start. Students with unpaid balances will not receive exam cards.',
    tag: 'Finance',
    date: '28 Nov 2026',
  ),
  Announcement(
    title: 'Library extended hours',
    body: 'During the exam period the library will stay open until 10:00 PM, Saturday to Thursday. Bring your student ID.',
    tag: 'Campus',
    date: '25 Nov 2026',
  ),
  Announcement(
    title: 'Graduation clearance forms',
    body: 'Final-year students should collect their clearance forms from the registrar and return them signed by every department.',
    tag: 'Graduation',
    date: '20 Nov 2026',
  ),
];

class CalendarEvent {
  final DateTime date;
  final String title, type;
  CalendarEvent(this.date, this.title, this.type);
}

final calendarEvents = [
  CalendarEvent(DateTime(2026, 12, 10), 'Last day of classes', 'Classes'),
  CalendarEvent(DateTime(2026, 12, 14), 'Final exams begin', 'Exam'),
  CalendarEvent(DateTime(2026, 12, 24), 'Final exams end', 'Exam'),
  CalendarEvent(DateTime(2026, 12, 28), 'Semester break starts', 'Holiday'),
  CalendarEvent(DateTime(2027, 1, 18), 'Course registration opens', 'Admin'),
  CalendarEvent(DateTime(2027, 1, 25), 'New semester starts', 'Classes'),
  CalendarEvent(DateTime(2027, 3, 15), 'Mid-semester exams', 'Exam'),
];

class Course {
  final String code, title, instructor, schedule;
  final int credits;
  const Course({
    required this.code,
    required this.title,
    required this.instructor,
    required this.schedule,
    required this.credits,
  });
}

const courses = [
  Course(
    code: 'BCS 701',
    title: 'Computer Networks',
    instructor: 'Instructor TBA',
    schedule: 'Sat · 8:00 - 10:00',
    credits: 3,
  ),
  Course(
    code: 'BCS 702',
    title: 'C# Programming',
    instructor: 'Instructor TBA',
    schedule: 'Sun · 10:00 - 12:00',
    credits: 3,
  ),
  Course(
    code: 'BCS 703',
    title: 'Mobile App Development',
    instructor: 'Instructor TBA',
    schedule: 'Mon · 8:00 - 10:00',
    credits: 3,
  ),
  Course(
    code: 'BCS 704',
    title: 'Final Year Project',
    instructor: 'Instructor TBA',
    schedule: 'Tue · 10:00 - 12:00',
    credits: 4,
  ),
];

// =====================================================
// THEME
// =====================================================
class AppColors {
  static const ink = Color(0xFF0F3D3E); // deep teal
  static const mint = Color(0xFFDDF0E8);
  static const amber = Color(0xFFF2A93B);
  static const amberSoft = Color(0xFFFCEBCC);
  static const bg = Color(0xFFF6F9F8);
  static const line = Color(0xFFDCE5E2);
  static const text = Color(0xFF16231F);
  static const muted = Color(0xFF63746E);
}

class StudentApp extends StatelessWidget {
  const StudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.ink,
          primary: AppColors.ink,
          secondary: AppColors.amber,
        ),
        scaffoldBackgroundColor: AppColors.bg,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const AuthGate(),
        '/home': (_) => const DashboardPage(),
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/profile': (_) => const ProfilePage(),
        '/reset': (_) => const ResetPasswordPage(),
        '/announcements': (_) => const AnnouncementsPage(),
        '/calendar': (_) => const CalendarPage(),
        '/courses': (_) => const CoursesPage(),
      },
    );
  }
}

// Keeps content readable on wide browser windows
class Shell extends StatelessWidget {
  final Widget child;
  const Shell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: child,
      ),
    );
  }
}

// =====================================================
// PAGE 1: DASHBOARD
// =====================================================
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Shell(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header
            Container(
              padding: EdgeInsets.fromLTRB(
                24,
                MediaQuery.of(context).padding.top + 28,
                24,
                28,
              ),
              decoration: const BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Welcome',
                        style: TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Log out',
                        icon: const Icon(Icons.logout, color: Colors.white70),
                        onPressed: () async {
                          await AuthService.logout();
                          if (context.mounted) {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/',
                              (_) => false,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    student.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.school_outlined,
                          color: AppColors.amber,
                          size: 30,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.university,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                student.campus,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          student.id,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SectionTitle('Account'),
            NavTile(
              icon: Icons.person_outline,
              title: 'My profile',
              subtitle: 'View your student details',
              onTap: () => Navigator.pushNamed(context, '/profile'),
            ),
            NavTile(
              icon: Icons.lock_reset,
              title: 'Reset password',
              subtitle: 'Get a reset link by email',
              onTap: () => Navigator.pushNamed(context, '/reset'),
            ),

            const SectionTitle('University'),
            NavTile(
              icon: Icons.campaign_outlined,
              title: 'Announcements',
              subtitle: 'Latest news from the university',
              onTap: () => Navigator.pushNamed(context, '/announcements'),
            ),
            NavTile(
              icon: Icons.calendar_month_outlined,
              title: 'Academic calendar',
              subtitle: 'Semester dates and exams',
              onTap: () => Navigator.pushNamed(context, '/calendar'),
            ),
            NavTile(
              icon: Icons.menu_book_outlined,
              title: 'My courses',
              subtitle: 'Your registered courses',
              onTap: () => Navigator.pushNamed(context, '/courses'),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
    );
  }
}

class NavTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const NavTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.ink),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// PAGE 2: PROFILE
// =====================================================
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: Shell(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 12),
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: AppColors.ink,
                child: Text(
                  student.name[0],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                student.name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Center(
              child: Text(
                'University student',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  InfoRow(Icons.badge_outlined, 'Student ID', student.id),
                  const Divider(height: 1, color: AppColors.line),
                  InfoRow(Icons.mail_outline, 'Email', student.email),
                  const Divider(height: 1, color: AppColors.line),
                  InfoRow(
                    Icons.school_outlined,
                    'University',
                    student.university,
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  InfoRow(
                    Icons.location_city_outlined,
                    'Campus',
                    student.campus,
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  InfoRow(
                    Icons.computer_outlined,
                    'Department',
                    student.department,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const InfoRow(this.icon, this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.ink),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PAGE 3: RESET PASSWORD
// =====================================================
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String? _validate(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Enter your email address';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Enter a valid email address';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final err = await AuthService.sendReset(_email.text);
    if (!mounted) return;
    if (err != null) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    setState(() {
      _loading = false;
      _sent = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: Shell(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _sent ? _success(context) : _form(),
          ),
        ),
      ),
    );
  }

  Widget _form() {
    return Form(
      key: _formKey,
      child: ListView(
        key: const ValueKey('form'),
        children: [
          const SizedBox(height: 24),
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.lock_reset, size: 36, color: AppColors.ink),
          ),
          const SizedBox(height: 24),
          const Text(
            'Forgot your password?',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter the email linked to your account and we will send you a reset link.',
            style: TextStyle(color: AppColors.muted, height: 1.4),
          ),
          const SizedBox(height: 28),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            validator: _validate,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Email address',
              prefixIcon: const Icon(Icons.mail_outline),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.ink, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _loading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Send reset link',
                      style: TextStyle(fontSize: 16),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to dashboard'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _success(BuildContext context) {
    return Column(
      key: const ValueKey('done'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.mark_email_read_outlined,
          size: 64,
          color: AppColors.ink,
        ),
        const SizedBox(height: 20),
        const Text(
          'Check your inbox',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We sent a reset link to ${_email.text.trim()}.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted, height: 1.4),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Back to dashboard',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}

// =====================================================
// PAGE 4: ANNOUNCEMENTS
// =====================================================
class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      body: Shell(
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: announcements.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final a = announcements[i];
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  iconColor: AppColors.ink,
                  collapsedIconColor: AppColors.muted,
                  title: Text(
                    a.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            a.tag,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          a.date,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  children: [
                    Text(
                      a.body,
                      style: const TextStyle(
                        color: AppColors.text,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// =====================================================
// PAGE 5: ACADEMIC CALENDAR
// =====================================================
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _monthsFull = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final events = [...calendarEvents]
      ..sort((a, b) => a.date.compareTo(b.date));

    final children = <Widget>[];
    int? lastMonth;
    int? lastYear;
    for (final e in events) {
      if (e.date.month != lastMonth || e.date.year != lastYear) {
        children.add(
          Padding(
            padding: EdgeInsets.fromLTRB(4, children.isEmpty ? 0 : 22, 4, 10),
            child: Text(
              '${_monthsFull[e.date.month - 1]} ${e.date.year}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
        );
        lastMonth = e.date.month;
        lastYear = e.date.year;
      }
      children.add(_EventRow(event: e));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Academic calendar')),
      body: Shell(
        child: ListView(padding: const EdgeInsets.all(20), children: children),
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  final CalendarEvent event;
  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final isExam = event.type == 'Exam';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isExam ? AppColors.amberSoft : AppColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '${event.date.day}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  _months[event.date.month - 1],
                  style: const TextStyle(fontSize: 12, color: AppColors.ink),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  event.type,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PAGE 6: MY COURSES
// =====================================================
class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final totalCredits = courses.fold<int>(0, (sum, c) => sum + c.credits);

    return Scaffold(
      appBar: AppBar(title: const Text('My courses')),
      body: Shell(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    color: AppColors.amber,
                    size: 30,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '${courses.length} courses this semester',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '$totalCredits credits',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final c in courses) _CourseCard(course: c),
          ],
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Course course;
  const _CourseCard({required this.course});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  course.code,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${course.credits} credits',
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            course.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 18,
                color: AppColors.muted,
              ),
              const SizedBox(width: 6),
              Text(
                course.instructor,
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.schedule, size: 18, color: AppColors.muted),
              const SizedBox(width: 6),
              Text(
                course.schedule,
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
