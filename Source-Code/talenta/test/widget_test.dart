import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:talenta/main.dart';
import 'package:talenta/models/app_notification.dart';
import 'package:talenta/models/chat_thread.dart';
import 'package:talenta/models/favorite_item.dart';
import 'package:talenta/models/learn_request.dart';
import 'package:talenta/models/skill_item.dart';
import 'package:talenta/models/skill_review.dart';
import 'package:talenta/models/user_profile.dart';
import 'package:talenta/providers/request_provider.dart';
import 'package:talenta/repositories/chat_repository.dart';
import 'package:talenta/services/firestore_collections.dart';
import 'package:talenta/screens/chat_detail_screen.dart';
import 'package:talenta/screens/create_screen.dart';
import 'package:talenta/screens/edit_profile_screen.dart';
import 'package:talenta/screens/explore_screen.dart';
import 'package:talenta/screens/home_screen.dart';
import 'package:talenta/screens/learning_request_form_screen.dart';
import 'package:talenta/screens/login_screen.dart';
import 'package:talenta/screens/main_shell.dart';
import 'package:talenta/screens/mentor_profile_screen.dart';
import 'package:talenta/screens/my_skills_screen.dart';
import 'package:talenta/screens/notifications_screen.dart';
import 'package:talenta/screens/profile_screen.dart';
import 'package:talenta/screens/request_screen.dart';
import 'package:talenta/screens/saved_skills_screen.dart';
import 'package:talenta/screens/signup_screen.dart';
import 'package:talenta/screens/skill_detail_screen.dart';
import 'package:talenta/theme/app_theme.dart';
import 'package:talenta/widgets/skill_card.dart';

void main() {
  testWidgets('LoginScreen toggles password visibility and navigates to Signup', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    // Password is initially obscured; toggling visibility updates the icon.
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Sign Up button navigates to SignupScreen.
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Join Talenta'), findsOneWidget);
  });

  testWidgets('Forgot Password dialog opens and validates email', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Password'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);

    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    expect(find.text('Please enter your email'), findsOneWidget);
  });

  testWidgets('SignupScreen validates name, email, password, and confirm password', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const SignupScreen(),
      ),
    );

    // Empty submit triggers all required field errors.
    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.text('Register'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);

    // Mismatched confirm password shows mismatch error.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Aarav Menon',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'aarav@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'different',
    );
    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.text('Register'));
    await tester.pump();
    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches between all 5 tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MainShell(),
      ),
    );

    // Starts on Home tab.
    expect(find.text('Welcome to Talenta'), findsOneWidget);
    expect(
      find.text('Search skills, mentors, or opportunities...'),
      findsOneWidget,
    );
    expect(find.text('Skill Categories'), findsOneWidget);
    expect(find.text('Technology'), findsWidgets);
    expect(find.text('Art'), findsWidgets);
    expect(find.text('Music'), findsWidgets);
    expect(find.text('Recent Skill Offers'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Request Updates'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Request Updates'), findsOneWidget);

    // Switch to Explore.
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Explore'),
    ));
    await tester.pump();
    expect(find.text('Search by skill, category, or mentor...'), findsOneWidget);

    // Switch to Create.
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Create'),
    ));
    await tester.pump();
    expect(find.text('Submit a Skill'), findsOneWidget);

    // Switch to Request.
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Request'),
    ));
    await tester.pump();
    expect(find.text('No sent requests yet.'), findsOneWidget);

    // Switch to Profile.
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Profile'),
    ));
    await tester.pump();
    expect(find.text('Talenta Member'), findsOneWidget);
  });

  testWidgets('SkillCard displays title, mentor name, category, and rating', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: SkillCard(
              title: 'Flutter Animations',
              mentorName: 'Aarav Menon',
              category: 'Technology',
              rating: 4.9,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Flutter Animations'), findsOneWidget);
    expect(find.text('Aarav Menon'), findsOneWidget);
    expect(find.text('Technology'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('ExploreScreen displays streamed skills in a grid and filters', (
    WidgetTester tester,
  ) async {
    final Stream<List<SkillItem>> stream = Stream.value(const [
      SkillItem(
        id: '1',
        title: 'Flutter Architecture',
        mentorName: 'Aarav Menon',
        category: 'Technology',
        rating: 4.9,
      ),
      SkillItem(
        id: '2',
        title: 'Watercolor Basics',
        mentorName: 'Maya Lin',
        category: 'Art',
        rating: 4.7,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ExploreScreen(skillsStream: stream),
      ),
    );
    await tester.pump();

    expect(find.text('Flutter Architecture'), findsOneWidget);
    expect(find.text('Watercolor Basics'), findsOneWidget);

    await tester.tap(find.text('Art').first);
    await tester.pump();
    expect(find.text('Flutter Architecture'), findsNothing);
    expect(find.text('Watercolor Basics'), findsOneWidget);
  });

  testWidgets('ExploreScreen searches by skill name, category, and mentor name', (
    WidgetTester tester,
  ) async {
    final Stream<List<SkillItem>> stream = Stream.value(const [
      SkillItem(
        id: '1',
        title: 'Flutter Architecture',
        mentorName: 'Aarav Menon',
        category: 'Technology',
        rating: 4.9,
      ),
      SkillItem(
        id: '2',
        title: 'Watercolor Basics',
        mentorName: 'Maya Lin',
        category: 'Art',
        rating: 4.7,
      ),
      SkillItem(
        id: '3',
        title: 'Acoustic Guitar',
        mentorName: 'Noah Brooks',
        category: 'Music',
        rating: 4.8,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ExploreScreen(skillsStream: stream),
      ),
    );
    await tester.pump();

    final Finder searchField = find.byType(TextField);

    // Search by skill name
    await tester.enterText(searchField, 'Watercolor');
    await tester.pump();
    expect(find.text('Watercolor Basics'), findsOneWidget);
    expect(find.text('Flutter Architecture'), findsNothing);
    expect(find.text('Acoustic Guitar'), findsNothing);

    // Search by category
    await tester.enterText(searchField, 'Music');
    await tester.pump();
    expect(find.text('Acoustic Guitar'), findsOneWidget);
    expect(find.text('Watercolor Basics'), findsNothing);

    // Search by mentor name
    await tester.enterText(searchField, 'Aarav');
    await tester.pump();
    expect(find.text('Flutter Architecture'), findsOneWidget);
    expect(find.text('Acoustic Guitar'), findsNothing);

    // Clear search restores all skills
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(find.text('Flutter Architecture'), findsOneWidget);
    expect(find.text('Watercolor Basics'), findsOneWidget);
    expect(find.text('Acoustic Guitar'), findsOneWidget);
  });

  testWidgets('ExploreScreen sorts by newest, rating, and alphabetical order', (
    WidgetTester tester,
  ) async {
    final Stream<List<SkillItem>> stream = Stream.value([
      SkillItem(
        id: '1',
        title: 'Zebra Sketching',
        mentorName: 'Maya Lin',
        category: 'Art',
        rating: 4.5,
        createdAt: DateTime(2026, 1, 1),
      ),
      SkillItem(
        id: '2',
        title: 'Acoustic Guitar',
        mentorName: 'Noah Brooks',
        category: 'Music',
        rating: 5.0,
        createdAt: DateTime(2026, 1, 2),
      ),
      SkillItem(
        id: '3',
        title: 'Dart Mastery',
        mentorName: 'Aarav Menon',
        category: 'Technology',
        rating: 4.8,
        createdAt: DateTime(2026, 1, 3),
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ExploreScreen(skillsStream: stream),
      ),
    );
    await tester.pump();

    // Default: Newest -> Dart Mastery is first (leftmost in 3-col grid)
    expect(
      tester.getTopLeft(find.text('Dart Mastery')).dx <
          tester.getTopLeft(find.text('Zebra Sketching')).dx,
      isTrue,
    );

    // Switch to Top Rated -> Acoustic Guitar (5.0) is first
    await tester.tap(find.text('Sort: Newest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Top Rated'));
    await tester.pumpAndSettle();
    expect(find.text('Sort: Top Rated'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Acoustic Guitar')).dx <
          tester.getTopLeft(find.text('Dart Mastery')).dx,
      isTrue,
    );

    // Switch to A-Z -> Acoustic Guitar, Dart Mastery, Zebra Sketching
    await tester.tap(find.text('Sort: Top Rated'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A-Z'));
    await tester.pumpAndSettle();
    expect(find.text('Sort: A-Z'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Acoustic Guitar')).dx <
          tester.getTopLeft(find.text('Dart Mastery')).dx,
      isTrue,
    );
    expect(
      tester.getTopLeft(find.text('Dart Mastery')).dx <
          tester.getTopLeft(find.text('Zebra Sketching')).dx,
      isTrue,
    );
  });

  testWidgets(
      'SkillDetailScreen displays description, mentor profile, category, rating, and Request to Learn',
      (WidgetTester tester) async {
    const SkillItem skill = SkillItem(
      id: 'skill-1',
      title: 'Flutter Architecture',
      mentorName: 'Aarav Menon',
      category: 'Technology',
      rating: 4.9,
      description: 'Master state management, clean layers, and Firebase.',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const SkillDetailScreen(skill: skill),
      ),
    );

    expect(find.text('Flutter Architecture'), findsOneWidget);
    expect(find.text('Aarav Menon'), findsOneWidget);
    expect(find.text('Technology'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);
    expect(
      find.text('Master state management, clean layers, and Firebase.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Request to Learn'));
    await tester.tap(find.text('Request to Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Learning Request'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Message'),
      'I would love to learn Flutter architecture on weekends.',
    );
    await tester.ensureVisible(find.text('Submit Request'));
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();

    expect(find.text('Request Sent'), findsOneWidget);
  });

  test('Firestore collection models serialize and deserialize cleanly', () {
    final DateTime now = DateTime(2026, 12, 30, 22, 10);

    expect(FirestoreCollections.users, 'users');
    expect(FirestoreCollections.skills, 'skills');
    expect(FirestoreCollections.requests, 'requests');
    expect(FirestoreCollections.chats, 'chats');
    expect(FirestoreCollections.favorites, 'favorites');
    expect(FirestoreCollections.notifications, 'notifications');

    final UserProfile user = UserProfile(
      uid: 'u1',
      name: 'Aarav',
      email: 'aarav@example.com',
      createdAt: now,
    );
    expect(UserProfile.fromMap(user.toMap()).email, 'aarav@example.com');

    final LearnRequest req = LearnRequest(
      id: 'r1',
      skillId: 's1',
      skillTitle: 'Flutter',
      mentorName: 'Aarav',
      category: 'Technology',
      learnerUid: 'u2',
      learnerName: 'Maya',
      createdAt: now,
    );
    expect(LearnRequest.fromMap('r1', req.toMap()).status, 'Pending');

    final ChatThread thread = ChatThread(
      id: 'c1',
      participantIds: const ['u1', 'u2'],
      participantNames: const {'u1': 'Aarav', 'u2': 'Maya'},
      lastMessage: 'Hi!',
      lastSenderId: 'u1',
      updatedAt: now,
      unreadCount: 1,
    );
    expect(ChatThread.fromMap('c1', thread.toMap()).lastMessage, 'Hi!');

    final ChatMessage msg = ChatMessage(
      id: 'm1',
      senderId: 'u1',
      senderName: 'Aarav',
      text: 'Welcome!',
      sentAt: now,
    );
    expect(ChatMessage.fromMap('m1', msg.toMap()).text, 'Welcome!');

    final FavoriteItem fav = FavoriteItem(
      id: 'f1',
      userId: 'u1',
      skillId: 's1',
      skillTitle: 'Flutter',
      mentorName: 'Aarav',
      category: 'Technology',
      rating: 4.9,
      createdAt: now,
    );
    expect(FavoriteItem.fromMap('f1', fav.toMap()).rating, 4.9);

    final AppNotification notif = AppNotification(
      id: 'n1',
      userId: 'u1',
      title: 'New Request',
      body: 'Maya wants to learn Flutter',
      type: 'request',
      referenceId: 'r1',
      createdAt: now,
    );
    expect(AppNotification.fromMap('n1', notif.toMap()).isRead, isFalse);
  });

  testWidgets('HomeScreen displays streamed Firestore skills and requests', (
    WidgetTester tester,
  ) async {
    final Stream<List<SkillItem>> skillsStream = Stream.value(const [
      SkillItem(
        id: 's1',
        title: 'Firestore Mastery',
        mentorName: 'Aarav Menon',
        category: 'Technology',
        rating: 4.9,
      ),
    ]);

    final Stream<List<LearnRequest>> requestsStream = Stream.value(const [
      LearnRequest(
        id: 'r1',
        skillId: 's1',
        skillTitle: 'Mobile UI Workshop',
        mentorName: 'Maya Lin',
        category: 'Art',
        learnerUid: 'u2',
        learnerName: 'Noah',
        status: 'Pending',
      ),
      LearnRequest(
        id: 'r2',
        skillId: 's2',
        skillTitle: 'Flutter State Session',
        mentorName: 'Aarav Menon',
        category: 'Technology',
        learnerUid: 'u2',
        learnerName: 'Noah',
        status: 'Completed',
      ),
    ]);

    final Stream<List<ChatThread>> chatsStream = Stream.value([
      ChatThread(
        id: 'c1',
        participantIds: const ['u1', 'u2'],
        participantNames: const {'u1': 'Aarav', 'u2': 'Maya Lin'},
        lastMessage: 'See you at 5 PM!',
        lastSenderId: 'u2',
        updatedAt: DateTime(2026, 12, 31, 8, 10),
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(
          onNavigateToTab: (_) {},
          skillsStream: skillsStream,
          requestsStream: requestsStream,
          chatsStream: chatsStream,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Firestore Mastery'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Mobile UI Workshop'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Mobile UI Workshop'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Flutter State Session'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Flutter State Session'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('See you at 5 PM!'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('See you at 5 PM!'), findsOneWidget);
  });

  testWidgets('CreateScreen validates skill title and description and submits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const CreateScreen(),
      ),
    );

    // Empty submit shows validation errors
    await tester.ensureVisible(find.text('Publish Skill'));
    await tester.tap(find.text('Publish Skill'));
    await tester.pump();
    expect(find.text('Please enter a skill title'), findsOneWidget);
    expect(find.text('Please enter a description'), findsOneWidget);

    // Select Art category and enter valid title and description
    await tester.tap(find.text('Art'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Skill Title'),
      'Watercolor Landscapes',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Step-by-step watercolor painting techniques for beginners.',
    );

    await tester.ensureVisible(find.text('Publish Skill'));
    await tester.tap(find.text('Publish Skill'));
    await tester.pumpAndSettle();

    expect(
      find.text('Published "Watercolor Landscapes" in Art.'),
      findsOneWidget,
    );
  });

  testWidgets('MySkillsScreen lets users view, edit, and delete their skills', (
    WidgetTester tester,
  ) async {
    SkillItem? updatedSkill;
    String? deletedId;

    final Stream<List<SkillItem>> stream = Stream.value(const [
      SkillItem(
        id: 'skill-99',
        title: 'Flutter Animations',
        mentorName: 'Aarav Menon',
        category: 'Technology',
        rating: 4.9,
        ownerId: 'u1',
        description: 'Build smooth custom animations in Flutter.',
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MySkillsScreen(
          skillsStream: stream,
          onUpdateSkill: (skill) async {
            updatedSkill = skill;
          },
          onDeleteSkill: (id) async {
            deletedId = id;
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Flutter Animations'), findsOneWidget);

    // Edit skill
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Skill Title'),
      'Flutter Motion Design',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(updatedSkill?.title, 'Flutter Motion Design');

    // Delete skill
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(deletedId, 'skill-99');
  });

  testWidgets(
      'ProfileScreen displays username, email, bio, skills offered, skills learning, and photo placeholder',
      (WidgetTester tester) async {
    final Stream<UserProfile?> profileStream = Stream.value(
      UserProfile(
        uid: 'u1',
        name: 'Aarav Menon',
        email: 'aarav@talenta.app',
        createdAt: DateTime(2026, 12, 30),
        bio: 'Flutter mentor and UI enthusiast.',
        skillsOffered: const ['Flutter Architecture'],
        skillsLearning: const ['Digital Illustration'],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ProfileScreen(
          currentUid: 'u1',
          profileStream: profileStream,
          offeredSkillsStream: Stream.value(const [
            SkillItem(
              id: 's1',
              title: 'Dart Mastery',
              mentorName: 'Aarav Menon',
              category: 'Technology',
              rating: 4.9,
              ownerId: 'u1',
            ),
          ]),
          learningRequestsStream: Stream.value(const [
            LearnRequest(
              id: 'r1',
              skillId: 's2',
              skillTitle: 'Acoustic Guitar',
              mentorName: 'Noah Brooks',
              category: 'Music',
              learnerUid: 'u1',
              learnerName: 'Aarav Menon',
              status: 'Pending',
            ),
            LearnRequest(
              id: 'r2',
              skillId: 's3',
              skillTitle: 'Watercolor Basics',
              mentorName: 'Maya Lin',
              category: 'Art',
              learnerUid: 'u1',
              learnerName: 'Aarav Menon',
              status: 'Completed',
            ),
          ]),
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.text('Aarav Menon'), findsOneWidget);
    expect(find.text('aarav@talenta.app'), findsOneWidget);
    expect(find.text('Active Requests'), findsWidgets);
    expect(find.text('Completed Exchanges'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Watercolor Basics'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Watercolor Basics'), findsWidgets);
    expect(find.text('Acoustic Guitar'), findsWidgets);
    expect(find.text('Dart Mastery'), findsOneWidget);
  });

  testWidgets('EditProfileScreen updates name, bio, and skills', (
    WidgetTester tester,
  ) async {
    UserProfile? saved;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: EditProfileScreen(
          profile: UserProfile(
            uid: 'u1',
            name: 'Aarav',
            email: 'aarav@talenta.app',
            createdAt: DateTime(2026, 12, 30),
            bio: 'Old bio',
            skillsOffered: const ['Flutter'],
            skillsLearning: const ['Music'],
          ),
          onSaveProfile: (updated) async {
            saved = updated;
          },
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Aarav Menon',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Bio'),
      'Senior Flutter mentor',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Add a skill you teach...'),
      'Firebase',
    );
    await tester.tap(find.text('Add').first);
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextField, 'Add a skill you want to learn...'),
      'Spanish',
    );
    await tester.tap(find.text('Add').last);
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Save Changes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(saved?.name, 'Aarav Menon');
    expect(saved?.bio, 'Senior Flutter mentor');
    expect(saved?.skillsOffered, containsAll(<String>['Flutter', 'Firebase']));
    expect(saved?.skillsLearning, containsAll(<String>['Music', 'Spanish']));
  });

  testWidgets(
      'MentorProfileScreen displays bio, offered skills, ratings, and opportunities',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MentorProfileScreen(
          mentorName: 'Aarav Menon',
          mentorId: 'm1',
          primaryCategory: 'Technology',
          profileStream: Stream.value(
            UserProfile(
              uid: 'm1',
              name: 'Aarav Menon',
              email: 'aarav@talenta.app',
              createdAt: DateTime(2026, 12, 30),
              bio: 'Principal Flutter mentor and cloud architect.',
            ),
          ),
          skillsStream: Stream.value(const [
            SkillItem(
              id: 's1',
              title: 'Flutter Clean Architecture',
              mentorName: 'Aarav Menon',
              category: 'Technology',
              rating: 4.9,
              ownerId: 'm1',
            ),
          ]),
          opportunitiesStream: Stream.value(const [
            LearnRequest(
              id: 'o1',
              skillId: 's1',
              skillTitle: 'Weekend App Sprint',
              mentorName: 'Aarav Menon',
              category: 'Technology',
              learnerUid: 'u2',
              learnerName: 'Maya',
              note: 'Open for 2 learners',
            ),
          ]),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Aarav Menon'), findsWidgets);
    expect(find.text('4.9 Rating • 1 Skill'), findsOneWidget);
    expect(
      find.text('Principal Flutter mentor and cloud architect.'),
      findsOneWidget,
    );
    expect(find.text('Offered Skills'), findsOneWidget);
    expect(find.text('Flutter Clean Architecture'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Weekend App Sprint'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Available Opportunities'), findsOneWidget);
    expect(find.text('Weekend App Sprint'), findsOneWidget);
  });

  testWidgets(
      'LearningRequestFormScreen validates message and saves preferred learning method',
      (WidgetTester tester) async {
    LearnRequest? submitted;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LearningRequestFormScreen(
          skill: const SkillItem(
            id: 's1',
            title: 'Flutter Architecture',
            mentorName: 'Aarav Menon',
            category: 'Technology',
            rating: 4.9,
          ),
          onSubmitRequest: (req) async {
            submitted = req;
          },
        ),
      ),
    );

    // Empty submit triggers message validation
    await tester.ensureVisible(find.text('Submit Request'));
    await tester.tap(find.text('Submit Request'));
    await tester.pump();
    expect(
      find.text('Please enter a message for the mentor'),
      findsOneWidget,
    );

    // Select In-Person and enter valid message
    await tester.tap(find.text('In-Person'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Message'),
      'Looking for weekly hands-on mentoring sessions.',
    );
    await tester.ensureVisible(find.text('Submit Request'));
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();

    expect(submitted?.preferredMethod, 'In-Person');
    expect(
      submitted?.note,
      'Looking for weekly hands-on mentoring sessions.',
    );
  });

  testWidgets(
      'RequestScreen displays sent and received requests and allows creating and accepting',
      (WidgetTester tester) async {
    LearnRequest? created;
    String? updatedId;
    String? updatedStatus;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: RequestScreen(
          currentUid: 'u1',
          currentUserName: 'Aarav',
          requestsStream: Stream.value(const [
            LearnRequest(
              id: 'r1',
              skillId: 's1',
              skillTitle: 'Flutter Auth Integration',
              mentorName: 'Maya Lin',
              mentorId: 'u2',
              category: 'Technology',
              learnerUid: 'u1',
              learnerName: 'Aarav',
              preferredMethod: 'Video Call',
            ),
            LearnRequest(
              id: 'r2',
              skillId: 's2',
              skillTitle: 'Dart Architecture',
              mentorName: 'Aarav',
              mentorId: 'u1',
              category: 'Technology',
              learnerUid: 'u3',
              learnerName: 'Noah',
              preferredMethod: 'In-Person',
            ),
          ]),
          onCreateRequest: (req) async {
            created = req;
          },
          onUpdateStatus: (id, status) async {
            updatedId = id;
            updatedStatus = status;
          },
        ),
      ),
    );
    await tester.pump();

    // Sent tab shows r1 (learnerUid == u1), not r2
    expect(find.text('Flutter Auth Integration'), findsOneWidget);
    expect(find.text('Dart Architecture'), findsNothing);

    // Switch to Received tab -> shows r2 (mentorId == u1)
    await tester.tap(find.text('Received'));
    await tester.pumpAndSettle();
    expect(find.text('Dart Architecture'), findsOneWidget);
    expect(find.text('Flutter Auth Integration'), findsNothing);

    // Accept received request
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(updatedId, 'r2');
    expect(updatedStatus, 'Accepted');

    // Create a new request from AppBar
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Skill to Learn'),
      'Conversational Spanish',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Message'),
      'Want to practice speaking twice a week.',
    );
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(created?.skillTitle, 'Conversational Spanish');
    expect(created?.preferredMethod, 'Video Call');
  });

  test('LearnRequest enforces authorized status transitions', () {
    const LearnRequest pendingReq = LearnRequest(
      id: 'r1',
      skillId: 's1',
      skillTitle: 'Flutter',
      mentorName: 'Aarav',
      mentorId: 'mentor-1',
      category: 'Technology',
      learnerUid: 'learner-1',
      learnerName: 'Maya',
      status: 'Pending',
    );

    // Only mentor can accept or reject Pending requests
    expect(
      pendingReq.isAuthorizedForTransition(
        next: RequestStatus.accepted,
        actorUid: 'mentor-1',
        actorName: 'Aarav',
      ),
      isTrue,
    );
    expect(
      pendingReq.isAuthorizedForTransition(
        next: RequestStatus.rejected,
        actorUid: 'learner-1',
        actorName: 'Maya',
      ),
      isFalse,
    );
    expect(
      pendingReq.isAuthorizedForTransition(
        next: RequestStatus.completed,
        actorUid: 'mentor-1',
        actorName: 'Aarav',
      ),
      isFalse,
    );

    const LearnRequest acceptedReq = LearnRequest(
      id: 'r1',
      skillId: 's1',
      skillTitle: 'Flutter',
      mentorName: 'Aarav',
      mentorId: 'mentor-1',
      category: 'Technology',
      learnerUid: 'learner-1',
      learnerName: 'Maya',
      status: 'Accepted',
    );

    // Mentor or learner can mark Accepted as Completed, outsiders cannot
    expect(
      acceptedReq.isAuthorizedForTransition(
        next: RequestStatus.completed,
        actorUid: 'learner-1',
        actorName: 'Maya',
      ),
      isTrue,
    );
    expect(
      acceptedReq.isAuthorizedForTransition(
        next: RequestStatus.completed,
        actorUid: 'stranger-1',
        actorName: 'Stranger',
      ),
      isFalse,
    );
  });

  testWidgets(
      'RequestScope automatically updates request status across screens from stream',
      (WidgetTester tester) async {
    final StreamController<List<LearnRequest>> controller =
        StreamController<List<LearnRequest>>.broadcast();
    final RequestProvider provider =
        RequestProvider(overrideStream: controller.stream);
    addTearDown(() async {
      provider.dispose();
      await controller.close();
    });

    await tester.pumpWidget(
      RequestScope(
        requestProvider: provider,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const SkillDetailScreen(
            skill: SkillItem(
              id: 's1',
              title: 'Flutter Streams',
              mentorName: 'Aarav',
              category: 'Technology',
              rating: 4.9,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Request to Learn'), findsOneWidget);

    controller.add(const [
      LearnRequest(
        id: 'r1',
        skillId: 's1',
        skillTitle: 'Flutter Streams',
        mentorName: 'Aarav',
        category: 'Technology',
        learnerUid: 'u1',
        learnerName: 'Maya',
        status: 'Pending',
      ),
    ]);
    await tester.pump();
    expect(find.text('Request Pending'), findsOneWidget);

    controller.add(const [
      LearnRequest(
        id: 'r1',
        skillId: 's1',
        skillTitle: 'Flutter Streams',
        mentorName: 'Aarav',
        category: 'Technology',
        learnerUid: 'u1',
        learnerName: 'Maya',
        status: 'Accepted',
      ),
    ]);
    await tester.pump();
    expect(find.text('Request Accepted'), findsOneWidget);

    controller.add(const [
      LearnRequest(
        id: 'r1',
        skillId: 's1',
        skillTitle: 'Flutter Streams',
        mentorName: 'Aarav',
        category: 'Technology',
        learnerUid: 'u1',
        learnerName: 'Maya',
        status: 'Completed',
      ),
    ]);
    await tester.pump();
    expect(find.text('Request Completed'), findsOneWidget);
  });

  test('ChatRepository builds deterministic chat IDs to prevent duplicate chats', () {
    final String id1 = ChatRepository.buildDeterministicChatId(
      userA: 'mentor-1',
      userB: 'learner-2',
      skillId: 'skill-9',
    );
    final String id2 = ChatRepository.buildDeterministicChatId(
      userA: 'learner-2',
      userB: 'mentor-1',
      skillId: 'skill-9',
    );

    expect(id1, id2);
    expect(id1, 'learner-2_mentor-1_skill-9');
  });

  testWidgets(
      'ChatDetailScreen displays message bubbles, timestamps, sender details, and sends messages',
      (WidgetTester tester) async {
    ChatMessage? sentMessage;

    final ChatThread thread = ChatThread(
      id: 'u1_u2_s1',
      participantIds: const ['u1', 'u2'],
      participantNames: const {'u1': 'Aarav', 'u2': 'Maya Lin'},
      lastMessage: 'Looking forward to our session!',
      lastSenderId: 'u2',
      updatedAt: DateTime(2026, 12, 30, 23, 15),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ChatDetailScreen(
          thread: thread,
          currentUid: 'u1',
          currentUserName: 'Aarav',
          messagesStream: Stream.value([
            ChatMessage(
              id: 'm1',
              senderId: 'u2',
              senderName: 'Maya Lin',
              text: 'Hi Aarav, excited to start!',
              sentAt: DateTime(2026, 12, 30, 23, 14),
            ),
            ChatMessage(
              id: 'm2',
              senderId: 'u1',
              senderName: 'Aarav',
              text: 'Welcome! Let us schedule Friday.',
              sentAt: DateTime(2026, 12, 30, 23, 15),
            ),
          ]),
          onSendMessage: (msg) async {
            sentMessage = msg;
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Maya Lin'), findsWidgets);
    expect(find.text('Hi Aarav, excited to start!'), findsOneWidget);
    expect(find.text('23:14'), findsOneWidget);
    expect(find.text('Welcome! Let us schedule Friday.'), findsOneWidget);
    expect(find.text('23:15'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Type a message...'),
      'See you at 5 PM!',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(sentMessage?.text, 'See you at 5 PM!');
    expect(sentMessage?.senderId, 'u1');
  });

  testWidgets(
      'ChatDetailScreen streams chat history and updates realtime on send and receive',
      (WidgetTester tester) async {
    final StreamController<List<ChatMessage>> controller =
        StreamController<List<ChatMessage>>.broadcast();
    final List<ChatMessage> history = <ChatMessage>[
      ChatMessage(
        id: 'm1',
        senderId: 'u2',
        senderName: 'Maya Lin',
        text: 'Welcome to the chat!',
        sentAt: DateTime(2026, 12, 30, 23, 10),
      ),
    ];

    addTearDown(() async {
      await controller.close();
    });

    final ChatThread thread = ChatThread(
      id: 'u1_u2_s1',
      participantIds: const ['u1', 'u2'],
      participantNames: const {'u1': 'Aarav', 'u2': 'Maya Lin'},
      lastMessage: 'Welcome to the chat!',
      lastSenderId: 'u2',
      updatedAt: DateTime(2026, 12, 30, 23, 10),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ChatDetailScreen(
          thread: thread,
          currentUid: 'u1',
          currentUserName: 'Aarav',
          messagesStream: controller.stream,
          onSendMessage: (msg) async {
            history.add(msg);
            controller.add(List<ChatMessage>.from(history));
          },
        ),
      ),
    );

    // Emit initial chat history
    controller.add(List<ChatMessage>.from(history));
    await tester.pump();
    expect(find.text('Welcome to the chat!'), findsOneWidget);

    // Send a new message
    await tester.enterText(
      find.widgetWithText(TextField, 'Type a message...'),
      'Thanks Maya!',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Thanks Maya!'), findsOneWidget);

    // Receive a realtime reply from Firestore stream
    history.add(
      ChatMessage(
        id: 'm3',
        senderId: 'u2',
        senderName: 'Maya Lin',
        text: 'Let us start tomorrow at 10 AM.',
        sentAt: DateTime(2026, 12, 30, 23, 18),
      ),
    );
    controller.add(List<ChatMessage>.from(history));
    await tester.pumpAndSettle();
    expect(find.text('Let us start tomorrow at 10 AM.'), findsOneWidget);
  });

  testWidgets('SavedSkillsScreen displays saved skills and removes favorites', (
    WidgetTester tester,
  ) async {
    FavoriteItem? removed;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SavedSkillsScreen(
          favoritesStream: Stream.value([
            FavoriteItem(
              id: 'u1_s1',
              userId: 'u1',
              skillId: 's1',
              skillTitle: 'Flutter State Management',
              mentorName: 'Aarav Menon',
              category: 'Technology',
              rating: 4.9,
              createdAt: DateTime(2026, 12, 30),
            ),
          ]),
          onRemoveFavorite: (item) async {
            removed = item;
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Flutter State Management'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_rounded));
    await tester.pumpAndSettle();

    expect(removed?.skillId, 's1');
  });

  testWidgets(
      'Learners can rate and review completed exchanges and mentor profile displays reviews',
      (WidgetTester tester) async {
    SkillReview? submittedReview;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: RequestScreen(
          currentUid: 'u1',
          currentUserName: 'Maya',
          requestsStream: Stream.value(const [
            LearnRequest(
              id: 'req-done',
              skillId: 's1',
              skillTitle: 'Flutter Architecture',
              mentorName: 'Aarav Menon',
              mentorId: 'm1',
              category: 'Technology',
              learnerUid: 'u1',
              learnerName: 'Maya',
              status: 'Completed',
            ),
          ]),
          onSubmitReview: (review) async {
            submittedReview = review;
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Rate & Review'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Review'),
      'Clear explanations and practical code feedback!',
    );
    await tester.tap(find.text('Submit Review'));
    await tester.pumpAndSettle();

    expect(submittedReview?.rating, 5.0);
    expect(
      submittedReview?.comment,
      'Clear explanations and practical code feedback!',
    );

    // MentorProfileScreen displays live mentor rating and learner review
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MentorProfileScreen(
          mentorName: 'Aarav Menon',
          mentorId: 'm1',
          reviewsStream: Stream.value([
            SkillReview(
              id: 'req-done',
              requestId: 'req-done',
              skillId: 's1',
              skillTitle: 'Flutter Architecture',
              mentorId: 'm1',
              mentorName: 'Aarav Menon',
              learnerUid: 'u1',
              learnerName: 'Maya',
              rating: 5.0,
              comment: 'Clear explanations and practical code feedback!',
              createdAt: DateTime(2026, 12, 30),
            ),
          ]),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('5.0 (1 review) • 0 Skills'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Clear explanations and practical code feedback!'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Clear explanations and practical code feedback!'),
      findsOneWidget,
    );
  });

  testWidgets(
      'NotificationsScreen displays request, acceptance, rejection, and completed notifications and marks read',
      (WidgetTester tester) async {
    String? markedReadId;
    final DateTime now = DateTime(2026, 12, 31, 8, 10);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: NotificationsScreen(
          notificationsStream: Stream.value([
            AppNotification(
              id: 'n1',
              userId: 'u1',
              title: 'New Learning Request',
              body: 'Maya requested to learn Flutter.',
              type: 'request',
              createdAt: now,
            ),
            AppNotification(
              id: 'n2',
              userId: 'u1',
              title: 'Request Accepted',
              body: 'Aarav accepted your request.',
              type: 'acceptance',
              createdAt: now,
            ),
            AppNotification(
              id: 'n3',
              userId: 'u1',
              title: 'Request Rejected',
              body: 'Noah declined your request.',
              type: 'rejection',
              createdAt: now,
            ),
            AppNotification(
              id: 'n4',
              userId: 'u1',
              title: 'Exchange Completed',
              body: 'Skill exchange marked completed.',
              type: 'completed',
              isRead: true,
              createdAt: now,
            ),
          ]),
          onMarkAsRead: (id) async {
            markedReadId = id;
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('New Learning Request'), findsOneWidget);
    expect(find.text('Request Accepted'), findsOneWidget);
    expect(find.text('Request Rejected'), findsOneWidget);
    expect(find.text('Exchange Completed'), findsOneWidget);

    await tester.tap(find.text('New Learning Request'));
    await tester.pump();
    expect(markedReadId, 'n1');
  });

  testWidgets('LoginScreen Explore Demo Account signs in and navigates to MainShell', (
    WidgetTester tester,
  ) async {
    bool demoSignedIn = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LoginScreen(
          onDemoSignIn: () async {
            demoSignedIn = true;
          },
        ),
      ),
    );

    expect(find.text('Explore Demo Account'), findsOneWidget);
    await tester.ensureVisible(find.text('Explore Demo Account'));
    await tester.tap(find.text('Explore Demo Account'));
    await tester.pumpAndSettle();

    expect(demoSignedIn, isTrue);
    expect(find.text('Welcome to Talenta'), findsOneWidget);
  });
}
