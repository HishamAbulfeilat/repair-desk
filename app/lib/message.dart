/// One customer message, as the backend sends it.
enum Status { fresh, inProgress, done }

enum Urgency { high, normal, low }

enum AiStatus { pending, done, failed, skipped }

// "new" is a reserved word in Dart, so that status is called "fresh" here.
const _statusNames = {'new': Status.fresh, 'in_progress': Status.inProgress, 'done': Status.done};

extension StatusName on Status {
  String get apiName => _statusNames.entries.firstWhere((entry) => entry.value == this).key;
}

class Message {
  Message.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      customer = json['customer'],
      text = json['text'],
      receivedAt = DateTime.parse(json['received_at']).toLocal(),
      status = _statusNames[json['status']]!,
      urgency = Urgency.values.byName(json['urgency']),
      category = json['category'],
      summaryEn = json['summary_en'],
      summaryAr = json['summary_ar'],
      aiStatus = AiStatus.values.byName(json['ai_status']),
      suggestedReply = json['suggested_reply'],
      reply = json['reply'];

  final int id;
  final String customer;
  final String text;
  final DateTime receivedAt;
  final Status status;
  final Urgency urgency;
  final String category;
  final String summaryEn;
  final String summaryAr;
  final AiStatus aiStatus;
  final String suggestedReply;
  final String reply;
}
