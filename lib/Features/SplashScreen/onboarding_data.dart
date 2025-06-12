// filepath: lib/Features/SplashScreen/onboarding_data.dart
import 'package:flutter/material.dart';

class OnboardingPageData {
  final String title;
  final String description;
  final IconData icon;

  OnboardingPageData({
    required this.title,
    required this.description,
    required this.icon,
  });
}

final List<OnboardingPageData> onboardingPages = [
  OnboardingPageData(
    title: 'Controla y optimiza',
    description:
        'Gestiona todos tus envíos de forma sencilla y eficiente desde un solo lugar.',
    icon: Icons.local_shipping,
  ),
  OnboardingPageData(
    title: 'Tracking en tiempo real',
    description:
        'Sigue el estado de tus paquetes en tiempo real y recibe notificaciones automáticas.',
    icon: Icons.track_changes,
  ),
  OnboardingPageData(
    title: 'Historial completo',
    description:
        'Consulta el historial de todos tus envíos y accede a información detallada.',
    icon: Icons.history,
  ),
  OnboardingPageData(
    title: 'Alertas automáticas',
    description: 'Recibe alertas y recordatorios importantes sobre tus envíos.',
    icon: Icons.notifications_active,
  ),
];
