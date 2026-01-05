class ComplaintModel {
  final String id;
  final String userId;
  final String vendorId; // Optional if complaint is against a vendor or general
  final String subject;
  final String message;
  final String status; // 'pending', 'resolved', 'rejected'
  final DateTime timestamp;

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.vendorId,
    required this.subject,
    required this.message,
    required this.status,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'vendorId': vendorId,
      'subject': subject,
      'message': message,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ComplaintModel.fromMap(Map<String, dynamic> map, String id) {
    return ComplaintModel(
      id: id,
      userId: map['userId'] ?? '',
      vendorId: map['vendorId'] ?? '',
      subject: map['subject'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'pending',
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}
