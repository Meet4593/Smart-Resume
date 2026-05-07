import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  // Hive Box Names
  static const String resumeBox = 'resumes';
  static const String applicationBox = 'applications';
  static const String userBox = 'users';
  static const String settingsBox = 'settings';
  static const String syncQueueBox = 'sync_queue';

  // App Info
  static const String appName = 'Smart Resume Builder';
  static const String appVersion = '1.0.0';

  // Hive Type IDs
  static const int resumeModelTypeId = 0;
  static const int educationModelTypeId = 1;
  static const int experienceModelTypeId = 2;
  static const int jobApplicationModelTypeId = 3;
  static const int userModelTypeId = 4;
  static const int applicationStatusTypeId = 5;

  // Status Labels
  static const List<String> applicationStatuses = [
    'Applied',
    'Shortlisted',
    'Interview Scheduled',
    'Rejected',
    'Selected',
  ];

  // Status Colors
  static const Map<String, Color> statusColors = {
    'Applied': Color(0xFF2196F3),        // Blue
    'Shortlisted': Color(0xFFFF9800),    // Orange
    'Interview Scheduled': Color(0xFF9C27B0), // Purple
    'Rejected': Color(0xFFF44336),       // Red
    'Selected': Color(0xFF4CAF50),       // Green
  };

  // Spacing
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Border Radius
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusCircle = 100.0;

  // Animation Durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMed = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
}
