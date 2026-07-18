import 'dart:convert';

enum UserRole { client, worker }

enum JobType { standard, emergency }

enum JobStatus { posted, accepted, inProgress, completed, underReview, closed, disputed }

enum EscrowStatus { pending, funded, held, released, refunded, disputed }

enum DisputeLevel { aiReview, moderator, seniorOfficer, external }

class FxUser {
  final String id;
  String name;
  String email;
  String phone;
  String location;
  UserRole role;
  bool emailVerified;
  bool phoneVerified;
  bool idVerified; // Level 2 (Ghana Card scan)
  List<String> categories; // worker services
  String bio;
  double rating;
  int jobsDone;
  String? photoB64;          // profile photo (base64)
  List<String> gallery;      // previous work photos (base64 or URLs)
  List<String> videoTitles;  // previous work videos (titles; demo placeholders)
  String? ghanaCardNumber;   // e.g. GHA-123456789-0

  FxUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.location,
    required this.role,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.idVerified = false,
    this.categories = const [],
    this.bio = '',
    this.rating = 0,
    this.jobsDone = 0,
    this.photoB64,
    List<String>? gallery,
    List<String>? videoTitles,
    this.ghanaCardNumber,
  })  : gallery = gallery ?? [],
        videoTitles = videoTitles ?? [];

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'email': email, 'phone': phone,
        'location': location, 'role': role.name,
        'emailVerified': emailVerified, 'phoneVerified': phoneVerified,
        'idVerified': idVerified, 'categories': categories, 'bio': bio,
        'rating': rating, 'jobsDone': jobsDone,
        'photoB64': photoB64, 'gallery': gallery,
        'videoTitles': videoTitles, 'ghanaCardNumber': ghanaCardNumber,
      };

  factory FxUser.fromJson(Map<String, dynamic> j) => FxUser(
        id: j['id'], name: j['name'], email: j['email'], phone: j['phone'],
        location: j['location'],
        role: UserRole.values.byName(j['role']),
        emailVerified: j['emailVerified'] ?? false,
        phoneVerified: j['phoneVerified'] ?? false,
        idVerified: j['idVerified'] ?? false,
        categories: List<String>.from(j['categories'] ?? []),
        bio: j['bio'] ?? '', rating: (j['rating'] ?? 0).toDouble(),
        jobsDone: j['jobsDone'] ?? 0,
        photoB64: j['photoB64'],
        gallery: List<String>.from(j['gallery'] ?? []),
        videoTitles: List<String>.from(j['videoTitles'] ?? []),
        ghanaCardNumber: j['ghanaCardNumber'],
      );
}

class Job {
  final String id;
  String title;
  String description;
  String category;
  String area;
  JobType type;
  double budget;
  JobStatus status;
  EscrowStatus escrow;
  String clientId;
  String clientName;
  String? workerId;
  String? workerName;
  DateTime createdAt;
  DateTime? completedAt;
  List<String> evidenceNotes; // stands in for uploaded photos
  double get fee => budget * .10;
  double get workerPayout => budget - fee;

  Job({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.area,
    required this.type,
    required this.budget,
    required this.status,
    required this.escrow,
    required this.clientId,
    required this.clientName,
    this.workerId,
    this.workerName,
    required this.createdAt,
    this.completedAt,
    List<String>? evidenceNotes,
  }) : evidenceNotes = evidenceNotes ?? [];

  Map<String, dynamic> toJson() => {
        'id': id, 'title': title, 'description': description,
        'category': category, 'area': area, 'type': type.name,
        'budget': budget, 'status': status.name, 'escrow': escrow.name,
        'clientId': clientId, 'clientName': clientName,
        'workerId': workerId, 'workerName': workerName,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'evidenceNotes': evidenceNotes,
      };

  factory Job.fromJson(Map<String, dynamic> j) => Job(
        id: j['id'], title: j['title'], description: j['description'],
        category: j['category'], area: j['area'],
        type: JobType.values.byName(j['type']),
        budget: (j['budget']).toDouble(),
        status: JobStatus.values.byName(j['status']),
        escrow: EscrowStatus.values.byName(j['escrow']),
        clientId: j['clientId'], clientName: j['clientName'],
        workerId: j['workerId'], workerName: j['workerName'],
        createdAt: DateTime.parse(j['createdAt']),
        completedAt: j['completedAt'] == null ? null : DateTime.parse(j['completedAt']),
        evidenceNotes: List<String>.from(j['evidenceNotes'] ?? []),
      );
}

class ChatMessage {
  final String id;
  final String jobId;
  final String senderId;
  final String text;
  final DateTime at;
  ChatMessage({required this.id, required this.jobId, required this.senderId, required this.text, required this.at});

  Map<String, dynamic> toJson() =>
      {'id': id, 'jobId': jobId, 'senderId': senderId, 'text': text, 'at': at.toIso8601String()};
  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
      id: j['id'], jobId: j['jobId'], senderId: j['senderId'], text: j['text'], at: DateTime.parse(j['at']));
}

class Dispute {
  final String id;
  final String jobId;
  final String raisedBy;
  String reason;
  String description;
  DisputeLevel level;
  bool resolved;
  String? outcome;
  final DateTime createdAt;

  Dispute({
    required this.id,
    required this.jobId,
    required this.raisedBy,
    required this.reason,
    required this.description,
    this.level = DisputeLevel.aiReview,
    this.resolved = false,
    this.outcome,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id, 'jobId': jobId, 'raisedBy': raisedBy, 'reason': reason,
        'description': description, 'level': level.name,
        'resolved': resolved, 'outcome': outcome,
        'createdAt': createdAt.toIso8601String(),
      };
  factory Dispute.fromJson(Map<String, dynamic> j) => Dispute(
        id: j['id'], jobId: j['jobId'], raisedBy: j['raisedBy'],
        reason: j['reason'], description: j['description'],
        level: DisputeLevel.values.byName(j['level']),
        resolved: j['resolved'] ?? false, outcome: j['outcome'],
        createdAt: DateTime.parse(j['createdAt']),
      );
}

String encodeList(List<Map<String, dynamic>> items) => jsonEncode(items);
List<Map<String, dynamic>> decodeList(String raw) =>
    (jsonDecode(raw) as List).cast<Map<String, dynamic>>();


class Review {
  final String id;
  final String workerId;
  final String clientName;
  final double rating;
  final String text;
  final DateTime at;
  Review({required this.id, required this.workerId, required this.clientName,
      required this.rating, required this.text, required this.at});

  Map<String, dynamic> toJson() => {
        'id': id, 'workerId': workerId, 'clientName': clientName,
        'rating': rating, 'text': text, 'at': at.toIso8601String()};
  factory Review.fromJson(Map<String, dynamic> j) => Review(
      id: j['id'], workerId: j['workerId'], clientName: j['clientName'],
      rating: (j['rating']).toDouble(), text: j['text'], at: DateTime.parse(j['at']));
}

/// A public feed post — usually a recently completed job showcase.
class WorkPost {
  final String id;
  final String workerId;
  final String workerName;
  final String title;
  final String caption;
  final String category;
  final String area;
  final String? imageUrl; // network URL or base64
  final DateTime at;
  int likes;
  WorkPost({required this.id, required this.workerId, required this.workerName,
      required this.title, required this.caption, required this.category,
      required this.area, this.imageUrl, required this.at, this.likes = 0});

  Map<String, dynamic> toJson() => {
        'id': id, 'workerId': workerId, 'workerName': workerName,
        'title': title, 'caption': caption, 'category': category,
        'area': area, 'imageUrl': imageUrl, 'at': at.toIso8601String(),
        'likes': likes};
  factory WorkPost.fromJson(Map<String, dynamic> j) => WorkPost(
      id: j['id'], workerId: j['workerId'], workerName: j['workerName'],
      title: j['title'], caption: j['caption'], category: j['category'],
      area: j['area'], imageUrl: j['imageUrl'], at: DateTime.parse(j['at']),
      likes: j['likes'] ?? 0);
}
