class MessageModel {
  final String id;
  final String senderId;
  final String text;
  final DateTime? createdAt;
  final String type;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    this.createdAt,
    this.type = 'text',
  });

  factory MessageModel.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return MessageModel(
      id: id,
      senderId: data['senderId'] ?? '',
      text: data['text'] ?? '',
      createdAt: data['createdAt']?.toDate(),
      type: data['type'] ?? 'text',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'createdAt': createdAt,
      'type': type,
    };
  }
}
