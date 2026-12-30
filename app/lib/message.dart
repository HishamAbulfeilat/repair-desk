// "new" is a reserved word in Dart, so that status is called "fresh" here.
enum Status {
  fresh('new'),
  inProgress('in_progress'),
  done('done');

  const Status(this.apiName);
  final String apiName;
}

enum Urgency { high, normal, low }

enum AiStatus { pending, done, failed, skipped }

/// One customer message, as the backend sends it.
class Message {
  Message.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      customer = json['customer'],
      text = json['text'],
      receivedAt = DateTime.parse(json['received_at']).toLocal(),
      status = Status.values.firstWhere((status) => status.apiName == json['status']),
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
