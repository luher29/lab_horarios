import 'package:flutter/material.dart';

Color getCareerColor(String grupoId) {
  final id = grupoId.toLowerCase();
  return id.contains('sis') ? const Color(0xFFCCCC00) :
  id.contains('inf') ? const Color(0xFF669FE0) :
  id.contains('ind') ? const Color(0xFF58C46F) :
  id.contains('adm') ? const Color(0xFFF75F78) :
  id.contains('ele') ? const Color(0xFFFF2D2D) :
  id.contains('mec') ? const Color(0xFFFF7300) :
  const Color(0xFFE8ECF0);
}

Color getCareerTextColor(String grupoId) {
  final id = grupoId.toLowerCase();
  if (id.contains('sis')) return const Color(0xFF8A8A00);
  return getCareerColor(grupoId);
}