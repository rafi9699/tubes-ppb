import 'package:flutter/material.dart';
import 'package:streammatch/data/models/models.dart';

class SampleData {
  static const List<MoodOption> moods = [
    MoodOption(label: 'Santai',     emoji: '😌', description: 'Ringan & menghibur',  color: Color(0xFF4FC3F7)),
    MoodOption(label: 'Seru',       emoji: '🔥', description: 'Aksi & menegangkan', color: Color(0xFFFF6B35)),
    MoodOption(label: 'Emosional',  emoji: '🥹', description: 'Drama & menyentuh',  color: Color(0xFFEC407A)),
    MoodOption(label: 'Ketawa',     emoji: '😂', description: 'Komedi & lucu',       color: Color(0xFFFFD54F)),
    MoodOption(label: 'Misteri',    emoji: '🕵️', description: 'Thriller & teka-teki',color: Color(0xFF7C6FF7)),
    MoodOption(label: 'Inspiratif', emoji: '✨', description: 'Motivasi & nyata',    color: Color(0xFF1DB954)),
  ];
}
