import 'package:flutter/material.dart';

// Rutindeki tek bir adım
class RoutineStep {
  final String title;
  final IconData icon;
  final String image;
  final String duration;
  final String temp; // boşsa gösterilmez
  final String how;
  final String benefit;
  final String motivation;
  final List<String> products;
  bool done;

  RoutineStep({
    required this.title,
    this.icon = Icons.check_circle_outline,
    this.image = '',
    this.duration = '',
    this.temp = '',
    this.how = '',
    this.benefit = '',
    this.motivation = '',
    this.products = const [],
    this.done = false,
  });
}

// Rutin: makyaj/cilt, fitness veya kişisel
class Routine {
  final String id; // kalıcı kimlik (widget ve bildirimler de bunu kullanır)
  final String track; // 'fitness' | 'makeup' | 'custom'
  final String name;
  final String subtitle;
  final String intro;
  final String motivation;
  final IconData icon;
  final String image;
  final int hour; // varsayılan hatırlatma saati
  final int minute;
  final List<RoutineStep> steps;

  Routine({
    required this.id,
    required this.track,
    required this.name,
    this.subtitle = '',
    this.intro = '',
    this.motivation = 'Harikasın, bugünkü rutinini tamamladın! 🎉',
    this.icon = Icons.checklist,
    this.image = '',
    this.hour = 9,
    this.minute = 0,
    required this.steps,
  });

  int get doneCount => steps.where((s) => s.done).length;
  bool get isDone => steps.isNotEmpty && doneCount == steps.length;
}

// Evde yapılan maske
class HomeMask {
  final String name;
  final String benefit;
  final String skinType;
  final int minutes;
  final String frequency; // ne sıklıkla
  final String image;
  final IconData icon;
  final List<String> needs; // "Elimde ne var?" eşleşmesi için anahtar malzemeler
  final List<String> ingredients; // ölçüleriyle malzemeler
  final List<String> howTo;
  final String warning; // dikkat edilecekler
  final String swap; // malzeme yoksa alternatif

  HomeMask({
    required this.name,
    required this.benefit,
    required this.skinType,
    required this.minutes,
    required this.frequency,
    required this.image,
    required this.icon,
    required this.needs,
    required this.ingredients,
    required this.howTo,
    required this.warning,
    required this.swap,
  });
}
