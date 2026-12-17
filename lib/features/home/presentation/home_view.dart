import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'page_nav.dart';
import 'sections/about_section.dart';
import 'sections/approach_section.dart';
import 'sections/contact_section.dart';
import 'sections/experience_section.dart';
import 'sections/header_bar.dart';
import 'sections/hero_section.dart';
import 'sections/impact_section.dart';
import 'sections/tech_band.dart';
import 'sections/work_section.dart';

/// The single page: 9 blocks in order (HANDOFF §4) under a sticky header.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _scroll = ScrollController();
  final _keys = {
    for (final id in const [
      'hero',
      'work',
      'approach',
      'path',
      'about',
      'contact',
    ])
      id: GlobalKey(debugLabel: id),
  };

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _anchor(String id, Widget child) =>
      KeyedSubtree(key: _keys[id], child: child);

  @override
  Widget build(BuildContext context) {
    return PageNav(
      keys: _keys,
      controller: _scroll,
      child: Scaffold(
        backgroundColor: C.bg,
        body: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.only(top: Layout.headerHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _anchor('hero', const HeroSection()),
                    const ImpactSection(),
                    _anchor('work', const WorkSection()),
                    const TechBand(),
                    _anchor('approach', const ApproachSection()),
                    _anchor('path', const ExperienceSection()),
                    _anchor('about', const AboutSection()),
                    _anchor('contact', const ContactSection()),
                  ],
                ),
              ),
            ),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: HeaderBar(),
            ),
          ],
        ),
      ),
    );
  }
}
