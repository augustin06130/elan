import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/segment.dart';

class SegmentModel {
  final String id;
  final String bookId;
  final int segmentIndex;
  final String text;

  const SegmentModel({
    required this.id,
    required this.bookId,
    required this.segmentIndex,
    required this.text,
  });

  factory SegmentModel.fromJson(Map<String, dynamic> json) {
    return SegmentModel(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      segmentIndex: json['segmentIndex'] as int,
      text: json['text'] as String,
    );
  }

  factory SegmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SegmentModel.fromJson({'id': doc.id, ...data});
  }

  factory SegmentModel.fromEntity(Segment segment) {
    return SegmentModel(
      id: segment.id,
      bookId: segment.bookId,
      segmentIndex: segment.segmentIndex,
      text: segment.text,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'segmentIndex': segmentIndex,
      'text': text,
    };
  }

  Segment toEntity() {
    return Segment(
      id: id,
      bookId: bookId,
      segmentIndex: segmentIndex,
      text: text,
    );
  }
}
