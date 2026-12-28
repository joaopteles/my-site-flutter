import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/github_projects.dart';
import '../data/profile_data.dart';
import '../theme/app_theme.dart';
import '../utils/open_link.dart';
import '../widgets/animated_background.dart';
import '../widgets/animated_counter.dart';
import '../widgets/hover_card.dart';
import '../widgets/link_button.dart';
import '../widgets/logo_mark.dart';
import '../widgets/magnetic.dart';
import '../widgets/marquee.dart';
import '../widgets/phone_mockup.dart';
import '../widgets/reveal.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _experienceKey = GlobalKey();
  final GlobalKey _projectsKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  Offset _parallax = Offset.zero;
  bool _countersStarted = false;
  bool _menuOpen = false;

  // Começa com os cards fixos (fallback) e troca pelos repositórios
  // mais recentes do GitHub quando a API responde. Se falhar, os
  // cards fixos ficam — a página nunca quebra por causa disso.
  List<Project> _projects = ProfileData.projects;

  @override
  void initState() {
    super.initState();
    fetchGitHubProjects().then((List<Project>? projects) {
      if (!mounted || projects == null || projects.isEmpty) {
        return;
      }
      setState(() => _projects = projects);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final BuildContext? target = key.currentContext;
    if (target == null || !_scrollController.hasClients) {
      return;
    }
    final RenderObject? renderObject = target.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return;
    }
    // Offset manual (em vez de ensureVisible): desconta a altura da nav
    // fixa para o título da seção não ficar escondido atrás dela e
    // limita ao fim da página, sem rolar para área vazia.
    final double targetTop = renderObject.localToGlobal(Offset.zero).dy;
    final double destination = (_scrollController.offset + targetTop - 88)
        .clamp(0.0, _scrollController.position.maxScrollExtent);
    _scrollController.animateTo(
      destination,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  void _onHeroHover(PointerEvent event, Size size) {
    setState(() {
      _parallax = Offset(
        (event.localPosition.dx / size.width) * 2 - 1,
        (event.localPosition.dy / size.height) * 2 - 1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          SingleChildScrollView(
            controller: _scrollController,
            // Sem overscroll: a página termina no footer, sem rolar
            // para uma área vazia além do conteúdo.
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _hero(context),
                const SkillsMarquee(items: ProfileData.skills),
                _aboutSection(context),
                _experienceSection(context),
                _projectsSection(context),
                _contactSection(context),
                _footer(context),
              ],
            ),
          ),
          _scrollProgress(),
          if (_menuOpen && MediaQuery.sizeOf(context).width <= 920) ...<Widget>[
            // Toque fora do painel fecha o menu mobile.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _menuOpen = false),
                child: const ColoredBox(color: Colors.transparent),
              ),
            ),
            _mobileMenu(context),
          ],
          _navBar(context),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- nav
  Widget _scrollProgress() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _scrollController,
        builder: (BuildContext context, Widget? child) {
          double progress = 0;
          if (_scrollController.hasClients &&
              _scrollController.position.hasContentDimensions &&
              _scrollController.position.maxScrollExtent > 0) {
            progress = (_scrollController.offset /
                    _scrollController.position.maxScrollExtent)
                .clamp(0.0, 1.0);
          }
          return SizedBox(
            height: 3,
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.transparent,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
            ),
          );
        },
      ),
    );
  }

  Widget _navBar(BuildContext context) {
    final bool wide = MediaQuery.sizeOf(context).width > 920;
    return Positioned(
      top: 14,
      left: 16,
      right: 16,
      child: AnimatedBuilder(
        animation: _scrollController,
        builder: (BuildContext context, Widget? child) {
          final bool scrolled =
              _scrollController.hasClients && _scrollController.offset > 40;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: scrolled ? 0.09 : 0.04,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(
                          alpha: scrolled ? 0.16 : 0.08,
                        ),
                      ),
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
        child: Row(
          children: <Widget>[
            const LogoMark(size: 36),
            const SizedBox(width: 12),
            const Flexible(
              child: Text(
                ProfileData.name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15.5,
                ),
              ),
            ),
            const Spacer(),
            if (wide) ...<Widget>[
              _navLink('Sobre', () => _scrollTo(_aboutKey)),
              _navLink('Experiência', () => _scrollTo(_experienceKey)),
              _navLink('Projetos', () => _scrollTo(_projectsKey)),
              _navLink('Contato', () => _scrollTo(_contactKey)),
            ] else
              IconButton(
                tooltip: _menuOpen ? 'Fechar menu' : 'Abrir menu',
                onPressed: () => setState(() => _menuOpen = !_menuOpen),
                icon: Icon(
                  _menuOpen ? Icons.close : Icons.menu,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _navLink(String label, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: AppTheme.textSecondary),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  /// Painel do menu hambúrguer (mobile), sob a nav, no mesmo visual glass.
  Widget _mobileMenu(BuildContext context) {
    return Positioned(
      top: 84,
      left: 16,
      right: 16,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B0F14).withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _mobileMenuItem('Sobre', _aboutKey),
                _mobileMenuItem('Experiência', _experienceKey),
                _mobileMenuItem('Projetos', _projectsKey),
                _mobileMenuItem('Contato', _contactKey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mobileMenuItem(String label, GlobalKey key) {
    return TextButton(
      onPressed: () {
        setState(() => _menuOpen = false);
        _scrollTo(key);
      },
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  // --------------------------------------------------------------- hero
  Widget _hero(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final bool wide = size.width > 940;
    return MouseRegion(
      onHover: (PointerEvent event) => _onHeroHover(event, size),
      onExit: (_) => setState(() => _parallax = Offset.zero),
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: AnimatedBackground(parallax: _parallax)),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  wide ? 150 : 128,
                  24,
                  wide ? 96 : 64,
                ),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Expanded(flex: 6, child: _heroText(context)),
                          const SizedBox(width: 48),
                          Expanded(
                            flex: 4,
                            child: Center(
                              child: Reveal(
                                delay: const Duration(milliseconds: 350),
                                child: PhoneMockup(parallax: _parallax),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _heroText(context),
                          const SizedBox(height: 52),
                          Center(
                            child: Reveal(
                              delay: const Duration(milliseconds: 350),
                              child: PhoneMockup(parallax: _parallax),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroText(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool wide = MediaQuery.sizeOf(context).width > 940;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Reveal(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppTheme.accent.withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.location_on, size: 15, color: AppTheme.accent),
                SizedBox(width: 6),
                Text(
                  ProfileData.location,
                  style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        _kineticName(context, wide),
        const SizedBox(height: 18),
        Reveal(
          delay: const Duration(milliseconds: 420),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                'Eu construo com ',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textPrimary,
                  fontSize: wide ? 24 : 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const _RotatingWord(),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Reveal(
          delay: const Duration(milliseconds: 540),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              '${ProfileData.role} na ${ProfileData.company}. '
              '${ProfileData.tagline}. '
              'Este site é Flutter de ponta a ponta: roda na web e '
              'vira app Android a partir do mesmo código.',
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
        const SizedBox(height: 34),
        Reveal(
          delay: const Duration(milliseconds: 660),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            children: <Widget>[
              const Magnetic(
                child: LinkButton(
                  label: 'LinkedIn',
                  url: ProfileData.linkedInUrl,
                  icon: Icons.work,
                  filled: true,
                ),
              ),
              const Magnetic(
                child: LinkButton(
                  label: 'GitHub',
                  url: ProfileData.gitHubUrl,
                  icon: Icons.code,
                ),
              ),
              Magnetic(
                child: OutlinedButton.icon(
                  onPressed: () => _scrollTo(_projectsKey),
                  icon: const Icon(Icons.arrow_downward, size: 19),
                  label: const Text('Ver projetos'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Tipografia cinética: nome revelado palavra por palavra,
  /// com gradiente na segunda linha.
  Widget _kineticName(BuildContext context, bool wide) {
    final TextStyle base = TextStyle(
      color: Colors.white,
      fontSize: wide ? 68 : 46,
      fontWeight: FontWeight.w900,
      height: 1.04,
      letterSpacing: -1.6,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 16,
          children: <Widget>[
            Reveal(
              delay: const Duration(milliseconds: 80),
              child: Text('João', style: base),
            ),
            Reveal(
              delay: const Duration(milliseconds: 200),
              child: Text('Pedro', style: base),
            ),
          ],
        ),
        Reveal(
          delay: const Duration(milliseconds: 320),
          child: ShaderMask(
            shaderCallback: (Rect bounds) {
              return const LinearGradient(
                colors: <Color>[
                  AppTheme.accent,
                  AppTheme.accentSecondary,
                  Color(0xFFF472B6),
                ],
              ).createShader(bounds);
            },
            child: Text('Teles.', style: base.copyWith(color: Colors.white)),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------- sobre
  Widget _aboutSection(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool wide = MediaQuery.sizeOf(context).width > 860;
    return Section(
      key: _aboutKey,
      eyebrow: 'Sobre',
      title: 'Mobile com arquitetura, produto e time',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ScrollReveal(
            controller: _scrollController,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Text(ProfileData.about, style: theme.textTheme.bodyLarge),
            ),
          ),
          const SizedBox(height: 36),
          // Bento grid: sobre + stack + contadores.
          ScrollReveal(
            controller: _scrollController,
            delay: const Duration(milliseconds: 120),
            onVisible: () {
              if (!_countersStarted) {
                setState(() => _countersStarted = true);
              }
            },
            child: wide
                // IntrinsicHeight: dentro do SingleChildScrollView a altura
                // é ilimitada; sem ele, o stretch do Row gera erro de
                // layout (unbounded height) e as seções somem no desktop.
                ? IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(flex: 5, child: _stackCard(context)),
                        const SizedBox(width: 18),
                        Expanded(flex: 4, child: _countersCard(context)),
                        const SizedBox(width: 18),
                        Expanded(flex: 3, child: _focusCard(context)),
                      ],
                    ),
                  )
                : Column(
                    children: <Widget>[
                      _stackCard(context),
                      const SizedBox(height: 18),
                      _countersCard(context),
                      const SizedBox(height: 18),
                      _focusCard(context),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _stackCard(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return HoverCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.layers, color: AppTheme.accent, size: 26),
          const SizedBox(height: 16),
          Text('Stack principal', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: <Widget>[
              for (final String skill in ProfileData.skills)
                Chip(label: Text(skill)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _countersCard(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    Widget counter(int value, String label, {String suffix = ''}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AnimatedCounter(
            value: value,
            start: _countersStarted,
            suffix: suffix,
          ),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodyMedium),
        ],
      );
    }

    return HoverCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.insights, color: AppTheme.accent, size: 26),
          const SizedBox(height: 16),
          counter(ProfileData.skills.length, 'tecnologias no stack'),
          const SizedBox(height: 22),
          counter(2, 'plataformas: Android e iOS'),
          const SizedBox(height: 22),
          counter(1, 'código Flutter para web e app'),
        ],
      ),
    );
  }

  Widget _focusCard(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return HoverCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.explore, color: AppTheme.accent, size: 26),
          const SizedBox(height: 16),
          Text('Foco atual', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Text(
            'Flutter como plataforma principal, arquitetura limpa '
            'e liderança técnica de times mobile na dti digital.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------- experiência
  Widget _experienceSection(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Section(
      key: _experienceKey,
      eyebrow: 'Trajetória',
      title: 'Experiência',
      child: Column(
        children: <Widget>[
          for (int i = 0; i < ProfileData.experiences.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ScrollReveal(
                controller: _scrollController,
                delay: Duration(milliseconds: i * 110),
                child: HoverCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          gradient: LinearGradient(
                            colors: <Color>[
                              AppTheme.accent.withValues(alpha: 0.25),
                              AppTheme.accentSecondary.withValues(alpha: 0.25),
                            ],
                          ),
                          border: Border.all(
                            color: AppTheme.accent.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.phone_android,
                          color: AppTheme.accent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              ProfileData.experiences[i].title,
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              ProfileData.experiences[i].company,
                              style: const TextStyle(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              ProfileData.experiences[i].description,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ projetos
  Widget _projectsSection(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool wide = MediaQuery.sizeOf(context).width > 860;
    final List<Widget> cards = <Widget>[
      for (int i = 0; i < _projects.length; i++)
        ScrollReveal(
          controller: _scrollController,
          delay: Duration(milliseconds: (i % 3) * 120),
          child: HoverCard(
            onTap: () => openLink(_projects[i].url),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentSecondary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _projects[i].tag,
                        style: const TextStyle(
                          color: Color(0xFFC7D2FE),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (_projects[i].stars > 0) ...<Widget>[
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFBBF24),
                        size: 17,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_projects[i].stars}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    const Icon(
                      Icons.arrow_outward,
                      color: AppTheme.textSecondary,
                      size: 19,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  _projects[i].title,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 9),
                Text(
                  _projects[i].description,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
    ];

    // Desktop: fileiras de até 3 cards (sem stretch, para não quebrar
    // o layout dentro do scroll). Mobile: coluna única.
    final Widget grid;
    if (wide) {
      final List<Widget> rows = <Widget>[];
      for (int start = 0; start < cards.length; start += 3) {
        final int end = (start + 3).clamp(0, cards.length);
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = start; i < end; i++) ...<Widget>[
                if (i > start) const SizedBox(width: 18),
                Expanded(child: cards[i]),
              ],
              // Completa a fileira para os cards manterem a largura.
              for (int i = end; i < start + 3; i++) ...<Widget>[
                const SizedBox(width: 18),
                const Expanded(child: SizedBox.shrink()),
              ],
            ],
          ),
        );
        if (end < cards.length) {
          rows.add(const SizedBox(height: 18));
        }
      }
      grid = Column(children: rows);
    } else {
      grid = Column(
        children: <Widget>[
          for (int i = 0; i < cards.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 16),
            cards[i],
          ],
        ],
      );
    }

    return Section(
      key: _projectsKey,
      eyebrow: 'Projetos',
      title: 'O que estou construindo',
      child: grid,
    );
  }

  // ------------------------------------------------------------- contato
  Widget _contactSection(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Section(
      key: _contactKey,
      eyebrow: 'Contato',
      title: 'Vamos conversar?',
      child: ScrollReveal(
        controller: _scrollController,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(36),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFF12314D), Color(0xFF1B1F4B)],
            ),
            border: Border.all(color: AppTheme.accent.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Flutter, arquitetura mobile e liderança técnica.',
                style: theme.textTheme.headlineMedium?.copyWith(fontSize: 27),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Text(
                  'O melhor caminho para falar comigo é pelo LinkedIn. '
                  'Meu código e projetos públicos estão no GitHub.',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 26),
              const Wrap(
                spacing: 14,
                runSpacing: 14,
                children: <Widget>[
                  Magnetic(
                    child: LinkButton(
                      label: 'Chamar no LinkedIn',
                      url: ProfileData.linkedInUrl,
                      icon: Icons.work,
                      filled: true,
                    ),
                  ),
                  Magnetic(
                    child: LinkButton(
                      label: 'Ver GitHub',
                      url: ProfileData.gitHubUrl,
                      icon: Icons.code,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _footer(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
      child: Center(
        child: Text(
          '© ${DateTime.now().year} João Pedro Teles',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
        ),
      ),
    );
  }
}

/// Palavra rotativa do hero, com transição vertical suave.
class _RotatingWord extends StatefulWidget {
  const _RotatingWord();

  @override
  State<_RotatingWord> createState() => _RotatingWordState();
}

class _RotatingWordState extends State<_RotatingWord> {
  static const List<String> _words = <String>[
    'Flutter',
    'Dart',
    'Clean Architecture',
    'BLoC',
    'Firebase',
  ];

  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2200), (_) {
      if (mounted) {
        setState(() => _index = (_index + 1) % _words.length);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.sizeOf(context).width > 940;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 480),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.55),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
            ),
            child: child,
          ),
        );
      },
      child: ShaderMask(
        key: ValueKey<int>(_index),
        shaderCallback: (Rect bounds) {
          return const LinearGradient(
            colors: <Color>[AppTheme.accent, AppTheme.accentSecondary],
          ).createShader(bounds);
        },
        child: Text(
          '${_words[_index]}.',
          style: TextStyle(
            color: Colors.white,
            fontSize: wide ? 24 : 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
