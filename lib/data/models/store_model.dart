import 'package:flutter/material.dart';

class GiftModel {
  final String id;
  final String name;
  final String emoji;
  final int price;
  final String category; // كلاسيكي | فاخر | نادر
  final Color accentColor;
  final String effectLabel;

  const GiftModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.price,
    required this.category,
    required this.accentColor,
    this.effectLabel = '',
  });
}

class AvatarFrameModel {
  final String id;
  final String name;
  final String badgeText;
  final int price;
  final List<Color> gradientColors;
  final bool isAnimated;
  final String description;

  const AvatarFrameModel({
    required this.id,
    required this.name,
    required this.badgeText,
    required this.price,
    required this.gradientColors,
    this.isAnimated = false,
    this.description = '',
  });
}

class CoinPackageModel {
  final String id;
  final int coins;
  final int bonus;
  final String priceLabel;
  final bool isPopular;

  const CoinPackageModel({
    required this.id,
    required this.coins,
    required this.bonus,
    required this.priceLabel,
    this.isPopular = false,
  });

  int get totalCoins => coins + bonus;
}
