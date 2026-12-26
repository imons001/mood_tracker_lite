import 'package:flutter/material.dart';

// shared look for titles, so every page matches

// light forest green used by titles, the mood page tab bar and its Next button
const Color paleGreen = Color(0xFFCFE8C9);

// rounded title at the top of each page
const TextStyle pageTitleStyle = TextStyle(
  fontFamily: 'Quicksand',
  color: paleGreen,
  fontSize: 32,
  fontWeight: FontWeight.w700,
  shadows: [
    Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
  ],
);

// smaller version for section headings inside a page
final TextStyle sectionTitleStyle = pageTitleStyle.copyWith(fontSize: 24);
