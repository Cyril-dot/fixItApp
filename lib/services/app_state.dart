import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

/// Central app state. All data persists to local storage (shared_preferences).
/// The persistence layer is isolated here so it can later be swapped for a
/// Neon/Postgres-backed API without touching the UI.
class AppState extends ChangeNotifier {
  static const _uuid = Uuid();

  /// Bump this any time the hardcoded data in `_seed()` changes (new image
  /// URLs, new demo workers/posts, etc). On next launch, if the value stored
  /// on-device doesn't match, we wipe the old persisted demo data and reseed
  /// — otherwise your edits stay masked behind whatever got saved to
  /// SharedPreferences the first time the app ever ran.
  static const int _seedVersion = 7;

  ThemeMode themeMode = ThemeMode.light;
  FxUser? currentUser;
  String nvidiaApiKey = '';
  bool onboarded = false;

  final List<FxUser> users = [];
  final List<Job> jobs = [];
  final List<ChatMessage> messages = [];
  final List<Dispute> disputes = [];
  final List<Review> reviews = [];
  final List<WorkPost> posts = [];

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;
    themeMode = (p.getString('themeMode') == 'dark') ? ThemeMode.dark : ThemeMode.light;
    nvidiaApiKey = p.getString('nvidiaApiKey') ?? '';
    onboarded = p.getBool('onboarded') ?? false;

    final storedSeedVersion = p.getInt('seedVersion');
    final needsReseed = !p.containsKey('users') || storedSeedVersion != _seedVersion;

    if (!needsReseed) {
      users.addAll(decodeList(p.getString('users')!).map(FxUser.fromJson));
      jobs.addAll(decodeList(p.getString('jobs') ?? '[]').map(Job.fromJson));
      messages.addAll(decodeList(p.getString('messages') ?? '[]').map(ChatMessage.fromJson));
      disputes.addAll(decodeList(p.getString('disputes') ?? '[]').map(Dispute.fromJson));
      reviews.addAll(decodeList(p.getString('reviews') ?? '[]').map(Review.fromJson));
      posts.addAll(decodeList(p.getString('posts') ?? '[]').map(WorkPost.fromJson));
    } else {
      // Fresh install OR the hardcoded seed data has changed since this
      // device last saved it — clear out any stale persisted demo data
      // first so old picsum/placeholder values can't leak back in.
      users.clear();
      jobs.clear();
      messages.clear();
      disputes.clear();
      reviews.clear();
      posts.clear();
      _seed();
      await _persist();
      await p.setInt('seedVersion', _seedVersion);
    }
    final currentId = p.getString('currentUserId');
    if (currentId != null) {
      currentUser = users.where((u) => u.id == currentId).firstOrNull;
    }
    notifyListeners();
  }

  void _seed() {
    final workers = [
      FxUser(id: 'w1', name: 'Kwame Boateng', email: 'kwame@fixit.gh', phone: '+233241000001',
          location: 'Osu, Accra', role: UserRole.worker, emailVerified: true, phoneVerified: true,
          idVerified: true, categories: ['Plumbing'], bio: '12 years fixing pipes across Accra. Fast, tidy, guaranteed.',
          rating: 4.9, jobsDone: 214),
      FxUser(id: 'w2', name: 'Ama Serwaa', email: 'ama@fixit.gh', phone: '+233241000002',
          location: 'Madina, Accra', role: UserRole.worker, emailVerified: true, phoneVerified: true,
          idVerified: true, categories: ['Electrical'], bio: 'Certified electrician. Wiring, meters, solar installs.',
          rating: 4.8, jobsDone: 167),
      FxUser(id: 'w3', name: 'Yaw Mensah', email: 'yaw@fixit.gh', phone: '+233241000003',
          location: 'Tema', role: UserRole.worker, emailVerified: true, phoneVerified: true,
          idVerified: true, categories: ['Carpentry', 'Painting'], bio: 'Furniture, doors, full repaints. Clean finishes.',
          rating: 4.7, jobsDone: 98),
      FxUser(id: 'w4', name: 'Efua Adjei', email: 'efua@fixit.gh', phone: '+233241000004',
          location: 'Kaneshie, Accra', role: UserRole.worker, emailVerified: true, phoneVerified: true,
          idVerified: false, categories: ['Cleaning'], bio: 'Deep cleans for homes and offices.',
          rating: 4.6, jobsDone: 41),
    ];
    for (var i = 0; i < workers.length; i++) {
      final w = workers[i];
      w.gallery.addAll(List.generate(
          4, (k) => 'https://picsum.photos/seed/fixit_${w.id}_$k/600/400'));
      w.videoTitles.addAll(['Full job walkthrough', 'Before & after']);
    }
    users.addAll(workers);
    reviews.addAll([
      Review(id: 'r1', workerId: 'w1', clientName: 'Adwoa K.', rating: 5,
          text: 'Kwame fixed our burst pipe in under an hour. Clean work, fair price.',
          at: DateTime.now().subtract(const Duration(days: 3))),
      Review(id: 'r2', workerId: 'w1', clientName: 'Kojo A.', rating: 5,
          text: 'Very professional. Explained everything before starting.',
          at: DateTime.now().subtract(const Duration(days: 11))),
      Review(id: 'r3', workerId: 'w2', clientName: 'Esi B.', rating: 5,
          text: 'Ama rewired our shop safely and passed ECG inspection first time.',
          at: DateTime.now().subtract(const Duration(days: 6))),
      Review(id: 'r4', workerId: 'w3', clientName: 'Nana Y.', rating: 4,
          text: 'Beautiful wardrobe finish. Slight delay but great communication.',
          at: DateTime.now().subtract(const Duration(days: 15))),
      Review(id: 'r5', workerId: 'w4', clientName: 'Akos D.', rating: 5,
          text: 'The deep clean was spotless. Booking again monthly.',
          at: DateTime.now().subtract(const Duration(days: 2))),
    ]);
    posts.addAll([
      WorkPost(id: 'p1', workerId: 'w1', workerName: 'Kwame Boateng',
          title: 'Kitchen re-piping — Labone', caption: 'Replaced corroded galvanised pipes with PPR. No more leaks for this family!',
          category: 'Plumbing', area: 'Labone, Accra',
          imageUrl: 'assets/images/homepageImage1.jpg',
          at: DateTime.now().subtract(const Duration(hours: 7)), likes: 24),
      WorkPost(id: 'p2', workerId: 'w2', workerName: 'Ama Serwaa',
          title: 'Solar + inverter install — Tema', caption: '3kW hybrid system done and handed over. Dumsor-proof ✅',
          category: 'Electrical', area: 'Tema Comm. 25',
          imageUrl: 'assets/images/solar-inverter-installing.jpg',
          at: DateTime.now().subtract(const Duration(days: 1)), likes: 58),
      WorkPost(id: 'p3', workerId: 'w3', workerName: 'Yaw Mensah',
          title: 'Custom TV console — East Legon', caption: 'Iroko wood, matte finish. Client design brought to life.',
          category: 'Carpentry', area: 'East Legon, Accra',
          imageUrl: 'assets/images/customSetUp.jpg',
          at: DateTime.now().subtract(const Duration(days: 2)), likes: 41),
      WorkPost(id: 'p4', workerId: 'w4', workerName: 'Efua Adjei',
          title: 'Office deep clean — Airport City', caption: '400sqm office, overnight turnaround before Monday resumption.',
          category: 'Cleaning', area: 'Airport City, Accra',
          imageUrl: 'assets/images/Daily-and-Deep-Cleaning-with-Dura-Shine-Clean.jpg',
          at: DateTime.now().subtract(const Duration(days: 3)), likes: 17),
    ]);
    jobs.addAll([
      Job(id: 'j1', title: 'Leaking kitchen sink', description: 'Pipe under the sink drips constantly. Need it sealed or replaced.',
          category: 'Plumbing', area: 'Labone, Accra', type: JobType.standard, budget: 350,
          status: JobStatus.posted, escrow: EscrowStatus.funded, clientId: 'seedc', clientName: 'Adwoa K.',
          createdAt: DateTime.now().subtract(const Duration(hours: 5))),
      Job(id: 'j2', title: 'Ceiling fan installation (x3)', description: 'Three new fans to be mounted and wired in a 3-bed apartment.',
          category: 'Electrical', area: 'East Legon, Accra', type: JobType.standard, budget: 600,
          status: JobStatus.posted, escrow: EscrowStatus.funded, clientId: 'seedc', clientName: 'Kojo A.',
          createdAt: DateTime.now().subtract(const Duration(hours: 9))),
      Job(id: 'j3', title: 'EMERGENCY: burst pipe flooding', description: 'Water flooding the compound, main valve stuck.',
          category: 'Plumbing', area: 'Dansoman, Accra', type: JobType.emergency, budget: 500,
          status: JobStatus.posted, escrow: EscrowStatus.funded, clientId: 'seedc', clientName: 'Esi B.',
          createdAt: DateTime.now().subtract(const Duration(minutes: 22))),
    ]);
  }

  Future<void> _persist() async {
    final p = _prefs!;
    await p.setString('users', encodeList(users.map((e) => e.toJson()).toList()));
    await p.setString('jobs', encodeList(jobs.map((e) => e.toJson()).toList()));
    await p.setString('messages', encodeList(messages.map((e) => e.toJson()).toList()));
    await p.setString('disputes', encodeList(disputes.map((e) => e.toJson()).toList()));
    await p.setString('reviews', encodeList(reviews.map((e) => e.toJson()).toList()));
    await p.setString('posts', encodeList(posts.map((e) => e.toJson()).toList()));
  }

  // ---------- settings ----------
  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs?.setString('themeMode', themeMode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  void setApiKey(String key) {
    nvidiaApiKey = key.trim();
    _prefs?.setString('nvidiaApiKey', nvidiaApiKey);
    notifyListeners();
  }

  void completeOnboarding() {
    onboarded = true;
    _prefs?.setBool('onboarded', true);
    notifyListeners();
  }

  // ---------- auth ----------
  String? register({
    required String name,
    required String email,
    required String phone,
    required String location,
    required UserRole role,
    required String bio,
    required List<String> categories,
  }) {
    if (users.any((u) => u.email.toLowerCase() == email.toLowerCase())) {
      return 'An account with this email already exists.';
    }
    final user = FxUser(
      id: _uuid.v4(), name: name, email: email, phone: phone,
      location: location, role: role, bio: bio, categories: categories,
      emailVerified: true, phoneVerified: true, // simulated OTP step passes
    );
    users.add(user);
    currentUser = user;
    _prefs?.setString('currentUserId', user.id);
    _persist();
    notifyListeners();
    return null;
  }

  String? login(String email) {
    final user = users.where((u) => u.email.toLowerCase() == email.toLowerCase()).firstOrNull;
    if (user == null) return 'No account found for this email. Create one first.';
    currentUser = user;
    _prefs?.setString('currentUserId', user.id);
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    _prefs?.remove('currentUserId');
    notifyListeners();
  }

  void completeIdVerification({String? cardNumber}) {
    currentUser?.idVerified = true;
    if (cardNumber != null) currentUser?.ghanaCardNumber = cardNumber;
    _persist();
    notifyListeners();
  }

  void setProfilePhoto(String b64) {
    currentUser?.photoB64 = b64;
    _persist();
    notifyListeners();
  }

  void addGalleryPhoto(String b64) {
    currentUser?.gallery.add(b64);
    _persist();
    notifyListeners();
  }

  List<Review> reviewsFor(String workerId) =>
      reviews.where((r) => r.workerId == workerId).toList()
        ..sort((a, b) => b.at.compareTo(a.at));

  List<Job> completedJobsOf(String workerId) => jobs
      .where((j) => j.workerId == workerId && j.status == JobStatus.closed)
      .toList();

  void addReview(Job job, double rating, String text) {
    if (job.workerId == null) return;
    reviews.insert(0, Review(
        id: _uuid.v4(), workerId: job.workerId!,
        clientName: currentUser?.name ?? job.clientName,
        rating: rating, text: text, at: DateTime.now()));
    final worker = users.where((u) => u.id == job.workerId).firstOrNull;
    if (worker != null) {
      final rs = reviewsFor(worker.id);
      worker.rating = rs.isEmpty
          ? rating
          : rs.fold<double>(0, (s, r) => s + r.rating) / rs.length;
    }
    _persist();
    notifyListeners();
  }

  /// Maps job categories to local asset images used when a completed job
  /// auto-publishes a "done ✅" post to the feed.
  static const Map<String, String> _categoryImages = {
    'Plumbing': 'assets/images/homepageImage1.jpg',
    'Electrical': 'assets/images/solar-inverter-installing.jpg',
    'Carpentry': 'assets/images/customSetUp.jpg',
    'Cleaning': 'assets/images/Daily-and-Deep-Cleaning-with-Dura-Shine-Clean.jpg',
  };

  void publishPost(Job job) {
    posts.insert(0, WorkPost(
        id: _uuid.v4(), workerId: job.workerId ?? '',
        workerName: job.workerName ?? 'FixIt worker',
        title: '${job.title} — done ✅',
        caption: job.evidenceNotes.isNotEmpty
            ? job.evidenceNotes.last
            : 'Another job completed through FixIt escrow.',
        category: job.category, area: job.area,
        imageUrl: _categoryImages[job.category] ?? 'assets/images/homepageImage1.jpg',
        at: DateTime.now()));
    _persist();
    notifyListeners();
  }

  void likePost(WorkPost p) {
    p.likes += 1;
    _persist();
    notifyListeners();
  }

  // ---------- jobs ----------
  Job postJob({
    required String title,
    required String description,
    required String category,
    required String area,
    required JobType type,
    required double budget,
  }) {
    final job = Job(
      id: _uuid.v4(), title: title, description: description,
      category: category, area: area, type: type, budget: budget,
      status: JobStatus.posted, escrow: EscrowStatus.funded, // funded at post per escrow rules
      clientId: currentUser!.id, clientName: currentUser!.name,
      createdAt: DateTime.now(),
    );
    jobs.insert(0, job);
    _persist();
    notifyListeners();
    return job;
  }

  void acceptJob(Job job) {
    job.status = JobStatus.accepted;
    job.workerId = currentUser!.id;
    job.workerName = currentUser!.name;
    _persist();
    notifyListeners();
  }

  void startJob(Job job) {
    job.status = JobStatus.inProgress;
    _persist();
    notifyListeners();
  }

  void addEvidence(Job job, String note) {
    job.evidenceNotes.add(note);
    _persist();
    notifyListeners();
  }

  void markComplete(Job job) {
    job.status = JobStatus.underReview;
    job.completedAt = DateTime.now();
    _persist();
    notifyListeners();
  }

  void releasePayment(Job job) {
    job.status = JobStatus.closed;
    job.escrow = EscrowStatus.released;
    final worker = users.where((u) => u.id == job.workerId).firstOrNull;
    if (worker != null) worker.jobsDone += 1;
    publishPost(job);
    _persist();
    notifyListeners();
  }

  // ---------- chat ----------
  bool chatUnlocked(Job job) => job.escrow == EscrowStatus.funded || job.escrow == EscrowStatus.held;

  List<ChatMessage> messagesFor(String jobId) =>
      messages.where((m) => m.jobId == jobId).toList()..sort((a, b) => a.at.compareTo(b.at));

  /// Returns a warning string if the message violates platform rules
  /// (contact sharing / off-platform payment), mirroring the AI moderation layer.
  String? sendMessage(Job job, String text) {
    final banned = RegExp(r'(\+?\d{9,})|(@gmail|@yahoo|@hotmail)|(momo me directly)|(pay.*outside)|(whatsapp)', caseSensitive: false);
    if (banned.hasMatch(text)) {
      return 'For your protection, phone numbers, personal emails and off-platform payment requests are not allowed in chat.';
    }
    messages.add(ChatMessage(
        id: _uuid.v4(), jobId: job.id, senderId: currentUser!.id, text: text, at: DateTime.now()));
    _persist();
    notifyListeners();
    return null;
  }

  // ---------- disputes ----------
  Dispute raiseDispute(Job job, String reason, String description) {
    job.status = JobStatus.disputed;
    job.escrow = EscrowStatus.disputed;
    final d = Dispute(
        id: _uuid.v4(), jobId: job.id, raisedBy: currentUser!.id,
        reason: reason, description: description, createdAt: DateTime.now());
    disputes.insert(0, d);
    _persist();
    notifyListeners();
    return d;
  }

  void escalateDispute(Dispute d) {
    final next = {
      DisputeLevel.aiReview: DisputeLevel.moderator,
      DisputeLevel.moderator: DisputeLevel.seniorOfficer,
      DisputeLevel.seniorOfficer: DisputeLevel.external,
      DisputeLevel.external: DisputeLevel.external,
    };
    d.level = next[d.level]!;
    _persist();
    notifyListeners();
  }

  void resolveDispute(Dispute d, String outcome) {
    d.resolved = true;
    d.outcome = outcome;
    final job = jobs.where((j) => j.id == d.jobId).firstOrNull;
    if (job != null) {
      job.status = JobStatus.closed;
      job.escrow = EscrowStatus.released;
    }
    _persist();
    notifyListeners();
  }

  // ---------- derived ----------
  List<Job> get myJobsAsClient => jobs.where((j) => j.clientId == currentUser?.id).toList();
  List<Job> get myJobsAsWorker => jobs.where((j) => j.workerId == currentUser?.id).toList();
  List<Job> get openJobs => jobs.where((j) => j.status == JobStatus.posted).toList();
  List<FxUser> get workers => users.where((u) => u.role == UserRole.worker).toList();

  double get walletBalance => myJobsAsWorker
      .where((j) => j.escrow == EscrowStatus.released)
      .fold(0, (sum, j) => sum + j.workerPayout);

  double get escrowHeld => (currentUser?.role == UserRole.client ? myJobsAsClient : myJobsAsWorker)
      .where((j) => j.escrow == EscrowStatus.funded || j.escrow == EscrowStatus.disputed)
      .fold(0, (sum, j) => sum + j.budget);
}