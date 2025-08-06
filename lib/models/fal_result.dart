class FalResult {
  final String imageUrl;
  final String comment;
  final DateTime date;

  FalResult({
    required this.imageUrl,
    required this.comment,
    required this.date,
  });

  factory FalResult.fromJson(Map<String, dynamic> json) {
    return FalResult(
      imageUrl: json['imageUrl'] ?? '',
      comment: json['comment'] ?? '',
      date: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
