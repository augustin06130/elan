import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user.dart';

class UserModel {
  final String uid;
  final bool isPremium;
  final int streak;
  final DateTime? lastReadingDate;
  final int badgeLevel;
  final int preferredTimeStart;
  final int preferredTimeEnd;
  final int readingDuration;
  final String? currentBookId;
  final int currentSegmentIndex;
  final String? fcmToken;
  final bool onboardingCompleted;

  const UserModel({
    required this.uid,
    this.isPremium = false,
    this.streak = 0,
    this.lastReadingDate,
    this.badgeLevel = 0,
    this.preferredTimeStart = 8,
    this.preferredTimeEnd = 22,
    this.readingDuration = 10,
    this.currentBookId,
    this.currentSegmentIndex = 0,
    this.fcmToken,
    this.onboardingCompleted = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      isPremium: json['isPremium'] as bool? ?? false,
      streak: json['streak'] as int? ?? 0,
      lastReadingDate: json['lastReadingDate'] != null
          ? (json['lastReadingDate'] as Timestamp).toDate()
          : null,
      badgeLevel: json['badgeLevel'] as int? ?? 0,
      preferredTimeStart: json['preferredTimeStart'] as int? ?? 8,
      preferredTimeEnd: json['preferredTimeEnd'] as int? ?? 22,
      readingDuration: json['readingDuration'] as int? ?? 10,
      currentBookId: json['currentBookId'] as String?,
      currentSegmentIndex: json['currentSegmentIndex'] as int? ?? 0,
      fcmToken: json['fcmToken'] as String?,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel.fromJson({'uid': doc.id, ...data});
  }

  factory UserModel.fromEntity(AppUser user) {
    return UserModel(
      uid: user.uid,
      isPremium: user.isPremium,
      streak: user.streak,
      lastReadingDate: user.lastReadingDate,
      badgeLevel: user.badgeLevel,
      preferredTimeStart: user.preferredTimeStart,
      preferredTimeEnd: user.preferredTimeEnd,
      readingDuration: user.readingDuration,
      currentBookId: user.currentBookId,
      currentSegmentIndex: user.currentSegmentIndex,
      fcmToken: user.fcmToken,
      onboardingCompleted: user.onboardingCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'isPremium': isPremium,
      'streak': streak,
      'lastReadingDate': lastReadingDate != null
          ? Timestamp.fromDate(lastReadingDate!)
          : null,
      'badgeLevel': badgeLevel,
      'preferredTimeStart': preferredTimeStart,
      'preferredTimeEnd': preferredTimeEnd,
      'readingDuration': readingDuration,
      'currentBookId': currentBookId,
      'currentSegmentIndex': currentSegmentIndex,
      'fcmToken': fcmToken,
      'onboardingCompleted': onboardingCompleted,
    };
  }

  AppUser toEntity() {
    return AppUser(
      uid: uid,
      isPremium: isPremium,
      streak: streak,
      lastReadingDate: lastReadingDate,
      badgeLevel: badgeLevel,
      preferredTimeStart: preferredTimeStart,
      preferredTimeEnd: preferredTimeEnd,
      readingDuration: readingDuration,
      currentBookId: currentBookId,
      currentSegmentIndex: currentSegmentIndex,
      fcmToken: fcmToken,
      onboardingCompleted: onboardingCompleted,
    );
  }
}
