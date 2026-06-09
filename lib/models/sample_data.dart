import 'package:flutter/material.dart';
import 'models.dart';
import '../theme/app_theme.dart';

class SampleData {
  static List<StreamPlatform> platforms = [
    StreamPlatform(name: 'Netflix',   initial: 'N', color: AppTheme.netflix),
    StreamPlatform(name: 'Disney+',   initial: 'D', color: AppTheme.disney),
    StreamPlatform(name: 'Vidio',     initial: 'V', color: AppTheme.vidio),
    StreamPlatform(name: 'Prime',     initial: 'P', color: AppTheme.prime),
  ];

  static const List<MoodOption> moods = [
    MoodOption(label: 'Santai',     emoji: '😌', description: 'Ringan & menghibur',  color: Color(0xFF4FC3F7)),
    MoodOption(label: 'Seru',       emoji: '🔥', description: 'Aksi & menegangkan', color: Color(0xFFFF6B35)),
    MoodOption(label: 'Emosional',  emoji: '🥹', description: 'Drama & menyentuh',  color: Color(0xFFEC407A)),
    MoodOption(label: 'Ketawa',     emoji: '😂', description: 'Komedi & lucu',       color: Color(0xFFFFD54F)),
    MoodOption(label: 'Misteri',    emoji: '🕵️', description: 'Thriller & teka-teki',color: Color(0xFF7C6FF7)),
    MoodOption(label: 'Inspiratif', emoji: '✨', description: 'Motivasi & nyata',    color: Color(0xFF1DB954)),
  ];

  static List<Movie> movies = [
    Movie(id:'1', title:'Oppenheimer', genre:'Drama · Sejarah', platform:'Prime',
      platformColor: AppTheme.prime, rating:8.9, year:2023, duration:'3j 0m',
      description:'Kisah J. Robert Oppenheimer yang memimpin proyek bom atom pertama.',
      posterUrl:'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=300&q=80',
      tags:['Serius','Inspiratif','Bersejarah']),
    Movie(id:'2', title:'Squid Game S2', genre:'Thriller · Drama', platform:'Netflix',
      platformColor: AppTheme.netflix, rating:7.8, year:2024, duration:'7 Eps',
      description:'Gi-hun kembali ke game mematikan untuk menghancurkan sistem dari dalam.',
      posterUrl:'https://images.unsplash.com/photo-1611532736597-de2d4265fba3?w=300&q=80',
      tags:['Tegang','Seru','Gelap'], isBookmarked: true),
    Movie(id:'3', title:'Guardians Vol. 3', genre:'Aksi · Sci-Fi', platform:'Disney+',
      platformColor: AppTheme.disney, rating:7.9, year:2023, duration:'2j 29m',
      description:'Perjalanan emosional para Guardian menyelamatkan Rocket dari masa lalunya.',
      posterUrl:'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=300&q=80',
      tags:['Emosional','Seru','Keluarga'], isBookmarked: true),
    Movie(id:'4', title:'The Bear S3', genre:'Drama · Komedi', platform:'Vidio',
      platformColor: AppTheme.vidio, rating:8.5, year:2024, duration:'10 Eps',
      description:'Carmy dan tim keras membangun restoran bintang lima dari nol.',
      posterUrl:'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=300&q=80',
      tags:['Intens','Inspiratif','Realistis']),
    Movie(id:'5', title:'Dune: Part Two', genre:'Sci-Fi · Epik', platform:'Netflix',
      platformColor: AppTheme.netflix, rating:8.8, year:2024, duration:'2j 46m',
      description:'Paul Atreides memimpin perang suci melawan kekuatan yang menghancurkan keluarganya.',
      posterUrl:'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=300&q=80',
      tags:['Epik','Serius','Visual memukau']),
    Movie(id:'6', title:'Avatar: The Way of Water', genre:'Fantasi · Aksi', platform:'Disney+',
      platformColor: AppTheme.disney, rating:7.6, year:2022, duration:'3j 12m',
      description:'Jake Sully dan keluarganya menghadapi ancaman baru di suku laut Metkayina.',
      posterUrl:'https://images.unsplash.com/photo-1518929458119-e5bf444c30f4?w=300&q=80',
      tags:['Visual memukau','Keluarga','Epik']),
    Movie(id:'7', title:'Poor Things', genre:'Komedi · Drama', platform:'Prime',
      platformColor: AppTheme.prime, rating:8.0, year:2023, duration:'2j 21m',
      description:'Seorang wanita dibangkitkan kembali menjelajahi dunia dengan perspektif polos.',
      posterUrl:'https://images.unsplash.com/photo-1485846234645-a62644f84728?w=300&q=80',
      tags:['Unik','Berani','Artistik']),
    Movie(id:'8', title:'Layangan Putus', genre:'Drama · Romansa', platform:'Vidio',
      platformColor: AppTheme.vidio, rating:8.1, year:2022, duration:'16 Eps',
      description:'Kisah rumah tangga yang diuji pengkhianatan dalam kehidupan modern Indonesia.',
      posterUrl:'https://images.unsplash.com/photo-1517697471339-4aa32003c11a?w=300&q=80',
      tags:['Emosional','Lokal','Relatable'], isBookmarked: true),
  ];

  static List<Movie> getTrending() => movies.take(4).toList();
  static List<Movie> getBookmarked() => movies.where((m) => m.isBookmarked).toList();
  static List<Movie> getForMood(String mood) => movies; // nanti dari API
}
