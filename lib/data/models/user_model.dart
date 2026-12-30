import 'package:flutter/material.dart';

class UserModel {
  final String id;
  final String name;
  final String handle;
  final String emoji;
  final List<Color> avatarColors;
  final String countryFlag;
  final int level;
  final int vipLevel;
  final bool isOnline;
  final String bio;
  final String? equippedFrameId;
  final int followers;
  final int following;
  final int giftsReceived;

  const UserModel({
    required this.id,
    required this.name,
    required this.handle,
    required this.emoji,
    required this.avatarColors,
    required this.countryFlag,
    required this.level,
    this.vipLevel = 0,
    this.isOnline = true,
    this.bio = '',
    this.equippedFrameId,
    this.followers = 0,
    this.following = 0,
    this.giftsReceived = 0,
  });

  UserModel copyWith({
    String? name,
    String? bio,
    String? equippedFrameId,
    bool clearFrame = false,
    int? followers,
    int? following,
    int? giftsReceived,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      handle: handle,
      emoji: emoji,
      avatarColors: avatarColors,
      countryFlag: countryFlag,
      level: level,
      vipLevel: vipLevel,
      isOnline: isOnline,
      bio: bio ?? this.bio,
      equippedFrameId:
          clearFrame ? null : (equippedFrameId ?? this.equippedFrameId),
      followers: followers ?? this.followers,
      following: following ?? this.following,
      giftsReceived: giftsReceived ?? this.giftsReceived,
    );
  }
}
