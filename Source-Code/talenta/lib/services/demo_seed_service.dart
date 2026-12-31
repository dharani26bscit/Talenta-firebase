import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification.dart';
import '../models/chat_thread.dart';
import '../models/favorite_item.dart';
import '../models/learn_request.dart';
import '../models/skill_item.dart';
import '../models/skill_review.dart';
import '../models/user_profile.dart';
import 'firestore_collections.dart';

class DemoSeedService {
  DemoSeedService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static final List<({String uid, String name, String email, String bio, List<String> offered, List<String> learning})>
      demoProfiles = [
    (
      uid: 'mentor_aarav',
      name: 'Aarav Menon',
      email: 'aarav.menon@talenta.app',
      bio: 'Principal Flutter & Firebase architect mentoring mobile builders.',
      offered: ['Flutter Clean Architecture', 'Firebase Security Rules', 'Dart Async & Streams', 'State Management Patterns'],
      learning: ['Digital Illustration', 'Conversational Spanish'],
    ),
    (
      uid: 'mentor_maya',
      name: 'Maya Lin',
      email: 'maya.lin@talenta.app',
      bio: 'Product designer & illustrator focused on Material 3 and brand craft.',
      offered: ['Design Systems in Figma', 'Watercolor Landscapes', 'Mobile UI Prototyping', 'Editorial Illustration'],
      learning: ['Flutter Animations', 'Acoustic Guitar'],
    ),
    (
      uid: 'mentor_noah',
      name: 'Noah Brooks',
      email: 'noah.brooks@talenta.app',
      bio: 'Session guitarist, audio producer, and songwriting coach.',
      offered: ['Acoustic Guitar Fundamentals', 'Lo-Fi Beat Production', 'Music Theory for Creators', 'Vocal Recording & Mixing'],
      learning: ['Startup Pitching', 'Strength & Mobility'],
    ),
    (
      uid: 'mentor_sofia',
      name: 'Sofia Vega',
      email: 'sofia.vega@talenta.app',
      bio: 'Bilingual language coach helping professionals speak with confidence.',
      offered: ['Conversational Spanish', 'Business French Essentials', 'Pronunciation & Fluency Lab', 'Travel Japanese Basics'],
      learning: ['Design Systems in Figma', 'Cloud Firestore'],
    ),
    (
      uid: 'mentor_liam',
      name: 'Liam Carter',
      email: 'liam.carter@talenta.app',
      bio: 'Certified strength coach and mobility specialist for busy creators.',
      offered: ['Strength & Mobility Coaching', 'Desk Posture & Recovery', 'HIIT Conditioning Blueprint', '5K Running Form & Endurance'],
      learning: ['Lo-Fi Beat Production', 'Product Analytics'],
    ),
    (
      uid: 'mentor_zoya',
      name: 'Zoya Khan',
      email: 'zoya.khan@talenta.app',
      bio: 'Startup advisor and growth strategist for early-stage teams.',
      offered: ['Startup Pitch & Storytelling', 'Go-To-Market Strategy', 'Product Discovery Interviews', 'Financial Modeling Basics'],
      learning: ['Flutter Clean Architecture', 'Watercolor Landscapes'],
    ),
  ];

  static final List<({String id, String title, String mentorId, String mentorName, String category, double rating, String description})>
      demoSkills = [
    // Technology (4)
    (id: 'skill_tech_1', title: 'Flutter Clean Architecture', mentorId: 'mentor_aarav', mentorName: 'Aarav Menon', category: 'Technology', rating: 4.9, description: 'Structure scalable Flutter apps with repositories, models, and reactive streams.'),
    (id: 'skill_tech_2', title: 'Firebase Security Rules', mentorId: 'mentor_aarav', mentorName: 'Aarav Menon', category: 'Technology', rating: 4.8, description: 'Write least-privilege Cloud Firestore rules and validate data ownership.'),
    (id: 'skill_tech_3', title: 'Dart Async & Streams', mentorId: 'mentor_aarav', mentorName: 'Aarav Menon', category: 'Technology', rating: 4.9, description: 'Master Futures, broadcast streams, and real-time UI updates in Dart.'),
    (id: 'skill_tech_4', title: 'State Management Patterns', mentorId: 'mentor_aarav', mentorName: 'Aarav Menon', category: 'Technology', rating: 4.7, description: 'Compare ChangeNotifier, InheritedNotifier, and stream-driven architectures.'),
    // Art (4)
    (id: 'skill_art_1', title: 'Design Systems in Figma', mentorId: 'mentor_maya', mentorName: 'Maya Lin', category: 'Art', rating: 4.9, description: 'Build reusable Material 3 tokens, typography scales, and component libraries.'),
    (id: 'skill_art_2', title: 'Watercolor Landscapes', mentorId: 'mentor_maya', mentorName: 'Maya Lin', category: 'Art', rating: 4.8, description: 'Learn wet-on-wet washes, color harmony, and atmospheric perspective.'),
    (id: 'skill_art_3', title: 'Mobile UI Prototyping', mentorId: 'mentor_maya', mentorName: 'Maya Lin', category: 'Art', rating: 4.8, description: 'Turn rough wireframes into interactive, user-tested mobile prototypes.'),
    (id: 'skill_art_4', title: 'Editorial Illustration', mentorId: 'mentor_maya', mentorName: 'Maya Lin', category: 'Art', rating: 4.7, description: 'Craft expressive visual metaphors and cohesive color palettes for stories.'),
    // Music (4)
    (id: 'skill_music_1', title: 'Acoustic Guitar Fundamentals', mentorId: 'mentor_noah', mentorName: 'Noah Brooks', category: 'Music', rating: 4.9, description: 'Build clean chord transitions, strumming grooves, and fingerpicking patterns.'),
    (id: 'skill_music_2', title: 'Lo-Fi Beat Production', mentorId: 'mentor_noah', mentorName: 'Noah Brooks', category: 'Music', rating: 4.8, description: 'Chop samples, layer warm chords, and mix chill drums in your DAW.'),
    (id: 'skill_music_3', title: 'Music Theory for Creators', mentorId: 'mentor_noah', mentorName: 'Noah Brooks', category: 'Music', rating: 4.7, description: 'Understand scales, chord progressions, and melody writing without jargon.'),
    (id: 'skill_music_4', title: 'Vocal Recording & Mixing', mentorId: 'mentor_noah', mentorName: 'Noah Brooks', category: 'Music', rating: 4.8, description: 'Capture clean home vocals and polish them with EQ, compression, and reverb.'),
    // Language (4)
    (id: 'skill_lang_1', title: 'Conversational Spanish', mentorId: 'mentor_sofia', mentorName: 'Sofia Vega', category: 'Language', rating: 4.9, description: 'Practice everyday dialogues, travel scenarios, and natural expressions.'),
    (id: 'skill_lang_2', title: 'Business French Essentials', mentorId: 'mentor_sofia', mentorName: 'Sofia Vega', category: 'Language', rating: 4.8, description: 'Navigate meetings, introductions, and professional emails in French.'),
    (id: 'skill_lang_3', title: 'Pronunciation & Fluency Lab', mentorId: 'mentor_sofia', mentorName: 'Sofia Vega', category: 'Language', rating: 4.8, description: 'Improve rhythm, intonation, and listening comprehension through guided drills.'),
    (id: 'skill_lang_4', title: 'Travel Japanese Basics', mentorId: 'mentor_sofia', mentorName: 'Sofia Vega', category: 'Language', rating: 4.7, description: 'Learn essential phrases, etiquette, and reading menus for trips to Japan.'),
    // Fitness (4)
    (id: 'skill_fit_1', title: 'Strength & Mobility Coaching', mentorId: 'mentor_liam', mentorName: 'Liam Carter', category: 'Fitness', rating: 4.9, description: 'Progressive bodyweight and kettlebell routines for joint health and strength.'),
    (id: 'skill_fit_2', title: 'Desk Posture & Recovery', mentorId: 'mentor_liam', mentorName: 'Liam Carter', category: 'Fitness', rating: 4.8, description: '15-minute daily mobility flows to undo hours of sitting at a desk.'),
    (id: 'skill_fit_3', title: 'HIIT Conditioning Blueprint', mentorId: 'mentor_liam', mentorName: 'Liam Carter', category: 'Fitness', rating: 4.7, description: 'High-efficiency interval workouts tailored to your fitness level.'),
    (id: 'skill_fit_4', title: '5K Running Form & Endurance', mentorId: 'mentor_liam', mentorName: 'Liam Carter', category: 'Fitness', rating: 4.8, description: 'Pacing strategies, cadence drills, and injury-free mileage building.'),
    // Business (4)
    (id: 'skill_biz_1', title: 'Startup Pitch & Storytelling', mentorId: 'mentor_zoya', mentorName: 'Zoya Khan', category: 'Business', rating: 4.9, description: 'Craft a compelling narrative, deck structure, and crisp investor Q&A.'),
    (id: 'skill_biz_2', title: 'Go-To-Market Strategy', mentorId: 'mentor_zoya', mentorName: 'Zoya Khan', category: 'Business', rating: 4.8, description: 'Define your ICP, launch channels, and first 100 customer playbook.'),
    (id: 'skill_biz_3', title: 'Product Discovery Interviews', mentorId: 'mentor_zoya', mentorName: 'Zoya Khan', category: 'Business', rating: 4.8, description: 'Run unbiased user interviews that uncover real pain points and willingness to pay.'),
    (id: 'skill_biz_4', title: 'Financial Modeling Basics', mentorId: 'mentor_zoya', mentorName: 'Zoya Khan', category: 'Business', rating: 4.7, description: 'Build unit economics, runway forecasts, and pricing models in spreadsheets.'),
  ];

  Future<void> seedDemoData({
    required String demoUid,
    required String demoName,
    required String demoEmail,
  }) async {
    final DateTime now = DateTime.now();
    final WriteBatch batch = _firestore.batch();

    // Current demo user's own profile
    batch.set(
      _firestore.collection(FirestoreCollections.users).doc(demoUid),
      UserProfile(
        uid: demoUid,
        name: demoName,
        email: demoEmail,
        bio: 'Exploring Talenta with the official demo account.',
        skillsOffered: const ['Flutter UI Polish', 'Rapid Prototyping'],
        skillsLearning: const ['Flutter Clean Architecture', 'Conversational Spanish'],
        createdAt: now.subtract(const Duration(days: 7)),
      ).toMap(),
      SetOptions(merge: true),
    );

    // Demo user's own published skill (for My Published Skills edit/delete)
    batch.set(
      _firestore.collection(FirestoreCollections.skills).doc('skill_demo_owned'),
      SkillItem(
        id: 'skill_demo_owned',
        title: 'Rapid Prototyping in Flutter',
        mentorName: demoName,
        category: 'Technology',
        rating: 4.9,
        ownerId: demoUid,
        description: 'Build interactive Material 3 prototypes in record time.',
        createdAt: now.subtract(const Duration(hours: 2)),
      ).toMap(),
      SetOptions(merge: true),
    );

    // 3. Learning requests (Pending, Accepted, Rejected, Completed)
    final List<LearnRequest> requests = [
      LearnRequest(
        id: 'req_demo_pending',
        skillId: 'skill_lang_1',
        skillTitle: 'Conversational Spanish',
        mentorName: 'Sofia Vega',
        mentorId: 'mentor_sofia',
        category: 'Language',
        learnerUid: demoUid,
        learnerName: demoName,
        note: 'Looking for 30-minute speaking practice twice a week.',
        preferredMethod: 'Video Call',
        status: RequestStatus.pending.label,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      LearnRequest(
        id: 'req_demo_accepted',
        skillId: 'skill_tech_1',
        skillTitle: 'Flutter Clean Architecture',
        mentorName: 'Aarav Menon',
        mentorId: 'mentor_aarav',
        category: 'Technology',
        learnerUid: demoUid,
        learnerName: demoName,
        note: 'Excited to review repository patterns and Firestore streams.',
        preferredMethod: 'Video Call',
        status: RequestStatus.accepted.label,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      LearnRequest(
        id: 'req_demo_rejected',
        skillId: 'skill_fit_3',
        skillTitle: 'HIIT Conditioning Blueprint',
        mentorName: 'Liam Carter',
        mentorId: 'mentor_liam',
        category: 'Fitness',
        learnerUid: demoUid,
        learnerName: demoName,
        note: 'Interested in early morning 6 AM sessions.',
        preferredMethod: 'In-Person',
        status: RequestStatus.rejected.label,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      LearnRequest(
        id: 'req_demo_completed',
        skillId: 'skill_art_1',
        skillTitle: 'Design Systems in Figma',
        mentorName: 'Maya Lin',
        mentorId: 'mentor_maya',
        category: 'Art',
        learnerUid: demoUid,
        learnerName: demoName,
        note: 'Would love feedback on my Material 3 color tokens.',
        preferredMethod: 'Video Call',
        status: RequestStatus.completed.label,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      LearnRequest(
        id: 'req_demo_received',
        skillId: 'skill_demo_owned',
        skillTitle: 'Rapid Prototyping in Flutter',
        mentorName: demoName,
        mentorId: demoUid,
        category: 'Technology',
        learnerUid: 'mentor_zoya',
        learnerName: 'Zoya Khan',
        note: 'Can we walk through prototyping a pitch app this Friday?',
        preferredMethod: 'Video Call',
        status: RequestStatus.pending.label,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
    ];

    for (final req in requests) {
      batch.set(
        _firestore.collection(FirestoreCollections.requests).doc(req.id),
        req.toMap(),
        SetOptions(merge: true),
      );
    }

    // 4. Sample conversations & messages
    final String chatId1 = 'chat_demo_aarav';
    batch.set(
      _firestore.collection(FirestoreCollections.chats).doc(chatId1),
      ChatThread(
        id: chatId1,
        participantIds: [demoUid, 'mentor_aarav'],
        participantNames: {demoUid: demoName, 'mentor_aarav': 'Aarav Menon'},
        lastMessage: 'Looking forward to our architecture review tomorrow!',
        lastSenderId: 'mentor_aarav',
        updatedAt: now.subtract(const Duration(minutes: 25)),
      ).toMap(),
      SetOptions(merge: true),
    );
    batch.set(
      _firestore
          .collection(FirestoreCollections.chats)
          .doc(chatId1)
          .collection(FirestoreCollections.chatMessages)
          .doc('msg_1'),
      ChatMessage(
        id: 'msg_1',
        senderId: demoUid,
        senderName: demoName,
        text: 'Hi Aarav! Thanks for accepting my Flutter request.',
        sentAt: now.subtract(const Duration(minutes: 40)),
      ).toMap(),
      SetOptions(merge: true),
    );
    batch.set(
      _firestore
          .collection(FirestoreCollections.chats)
          .doc(chatId1)
          .collection(FirestoreCollections.chatMessages)
          .doc('msg_2'),
      ChatMessage(
        id: 'msg_2',
        senderId: 'mentor_aarav',
        senderName: 'Aarav Menon',
        text: 'Looking forward to our architecture review tomorrow!',
        sentAt: now.subtract(const Duration(minutes: 25)),
      ).toMap(),
      SetOptions(merge: true),
    );

    final String chatId2 = 'chat_demo_maya';
    batch.set(
      _firestore.collection(FirestoreCollections.chats).doc(chatId2),
      ChatThread(
        id: chatId2,
        participantIds: [demoUid, 'mentor_maya'],
        participantNames: {demoUid: demoName, 'mentor_maya': 'Maya Lin'},
        lastMessage: 'Your Figma token setup looks super clean!',
        lastSenderId: 'mentor_maya',
        updatedAt: now.subtract(const Duration(hours: 5)),
      ).toMap(),
      SetOptions(merge: true),
    );
    batch.set(
      _firestore
          .collection(FirestoreCollections.chats)
          .doc(chatId2)
          .collection(FirestoreCollections.chatMessages)
          .doc('msg_1'),
      ChatMessage(
        id: 'msg_1',
        senderId: 'mentor_maya',
        senderName: 'Maya Lin',
        text: 'Your Figma token setup looks super clean!',
        sentAt: now.subtract(const Duration(hours: 5)),
      ).toMap(),
      SetOptions(merge: true),
    );

    // 5. Favorites
    final List<FavoriteItem> favorites = [
      FavoriteItem(
        id: '${demoUid}_skill_tech_1',
        userId: demoUid,
        skillId: 'skill_tech_1',
        skillTitle: 'Flutter Clean Architecture',
        mentorName: 'Aarav Menon',
        category: 'Technology',
        rating: 4.9,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      FavoriteItem(
        id: '${demoUid}_skill_music_1',
        userId: demoUid,
        skillId: 'skill_music_1',
        skillTitle: 'Acoustic Guitar Fundamentals',
        mentorName: 'Noah Brooks',
        category: 'Music',
        rating: 4.9,
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
      FavoriteItem(
        id: '${demoUid}_skill_biz_1',
        userId: demoUid,
        skillId: 'skill_biz_1',
        skillTitle: 'Startup Pitch & Storytelling',
        mentorName: 'Zoya Khan',
        category: 'Business',
        rating: 4.9,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
    ];
    for (final fav in favorites) {
      batch.set(
        _firestore.collection(FirestoreCollections.favorites).doc(fav.id),
        fav.toMap(),
        SetOptions(merge: true),
      );
    }

    // 6. Ratings & Reviews
    final List<SkillReview> reviews = [
      SkillReview(
        id: 'req_demo_completed',
        requestId: 'req_demo_completed',
        skillId: 'skill_art_1',
        skillTitle: 'Design Systems in Figma',
        mentorId: 'mentor_maya',
        mentorName: 'Maya Lin',
        learnerUid: demoUid,
        learnerName: demoName,
        rating: 5.0,
        comment: 'Clear walkthrough of Material 3 color roles and spacing!',
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      SkillReview(
        id: 'rev_aarav_1',
        requestId: 'rev_aarav_1',
        skillId: 'skill_tech_1',
        skillTitle: 'Flutter Clean Architecture',
        mentorId: 'mentor_aarav',
        mentorName: 'Aarav Menon',
        learnerUid: 'mentor_maya',
        learnerName: 'Maya Lin',
        rating: 5.0,
        comment: 'Super practical guidance on repository layers and streams.',
        createdAt: now.subtract(const Duration(days: 6)),
      ),
    ];
    for (final rev in reviews) {
      batch.set(
        _firestore.collection(FirestoreCollections.reviews).doc(rev.id),
        rev.toMap(),
        SetOptions(merge: true),
      );
    }

    // 7. Notifications
    final List<AppNotification> notifications = [
      AppNotification(
        id: 'notif_demo_1',
        userId: demoUid,
        title: 'New Learning Request',
        body: 'Zoya Khan requested to learn Rapid Prototyping in Flutter.',
        type: 'request',
        referenceId: 'req_demo_received',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      AppNotification(
        id: 'notif_demo_2',
        userId: demoUid,
        title: 'Request Accepted',
        body: 'Aarav Menon accepted your request for Flutter Clean Architecture.',
        type: 'acceptance',
        referenceId: 'req_demo_accepted',
        isRead: false,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: 'notif_demo_3',
        userId: demoUid,
        title: 'Request Rejected',
        body: 'Liam Carter declined your request for HIIT Conditioning Blueprint.',
        type: 'rejection',
        referenceId: 'req_demo_rejected',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      AppNotification(
        id: 'notif_demo_4',
        userId: demoUid,
        title: 'Exchange Completed',
        body: 'Skill exchange for Design Systems in Figma has been marked completed.',
        type: 'completed',
        referenceId: 'req_demo_completed',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
    ];
    for (final notif in notifications) {
      batch.set(
        _firestore.collection(FirestoreCollections.notifications).doc(notif.id),
        notif.toMap(),
        SetOptions(merge: true),
      );
    }

    await batch.commit();
  }
}
