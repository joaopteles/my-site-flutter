/// Conteúdo do site num lugar só, fácil de editar sem mexer nos widgets.
abstract final class ProfileData {
  static const String name = 'João Pedro Teles';
  static const String role = 'Mobile Engineering Lead';
  static const String tagline =
      'Flutter & Dart · Clean Architecture · BLoC · Firebase';
  static const String location = 'Belo Horizonte, MG — Brasil';
  static const String company = 'dti digital';

  static const String linkedInUrl =
      'https://www.linkedin.com/in/joaopedroteles/';
  static const String gitHubUrl = 'https://github.com/joaopteles';

  static const String about =
      'Sou Mobile Engineering Lead na dti digital, com foco em Flutter. '
      'Trabalho com arquitetura mobile, qualidade de código e liderança '
      'técnica de times que constroem produtos para Android e iOS. '
      'Este site é um protótipo em Flutter: o mesmo código roda na web '
      'e gera o app Android.';

  static const List<String> skills = <String>[
    'Flutter',
    'Dart',
    'Clean Architecture',
    'BLoC',
    'Firebase',
    'Android (Kotlin)',
    'iOS',
    'Arquitetura mobile',
    'Testes automatizados',
    'CI/CD',
    'Code review',
    'Scrum',
  ];

  static const List<Experience> experiences = <Experience>[
    Experience(
      title: 'Mobile Engineering Lead',
      company: 'dti digital',
      description:
          'Liderança técnica mobile, com foco em Flutter e na evolução '
          'da arquitetura dos produtos.',
    ),
    Experience(
      title: 'Mobile Tech Lead — Android',
      company: 'dti digital',
      description:
          'Referência técnica da frente Android, apoiando decisões de '
          'arquitetura e qualidade.',
    ),
    Experience(
      title: 'Lead Flutter Engineer',
      company: 'dti digital',
      description:
          'Construção de aplicações Flutter com Clean Architecture, '
          'BLoC e Firebase.',
    ),
    Experience(
      title: 'Flutter Software Engineer — projeto internacional',
      company: 'dti digital',
      description:
          'Desenvolvimento Flutter em projeto internacional, em '
          'colaboração com time distribuído.',
    ),
  ];

  static const List<Project> projects = <Project>[
    Project(
      title: 'Este site, em Flutter',
      description:
          'Protótipo do site pessoal refeito em Flutter Web, '
          'publicável no GitHub Pages e com app Android gerado '
          'do mesmo código.',
      url: gitHubUrl,
      tag: 'Flutter Web',
    ),
    Project(
      title: 'Site pessoal (versão atual)',
      description:
          'Versão anterior do site, em React, publicada no '
          'GitHub Pages.',
      url: 'https://joaopteles.github.io/my-site/',
      tag: 'React',
    ),
    Project(
      title: 'Novos projetos em breve',
      description:
          'Espaço reservado para publicar projetos e estudos '
          'de Flutter conforme forem saindo.',
      url: gitHubUrl,
      tag: 'Em breve',
    ),
  ];
}

class Experience {
  const Experience({
    required this.title,
    required this.company,
    required this.description,
  });

  final String title;
  final String company;
  final String description;
}

class Project {
  const Project({
    required this.title,
    required this.description,
    required this.url,
    required this.tag,
    this.stars = 0,
  });

  final String title;
  final String description;
  final String url;
  final String tag;

  /// Estrelas no GitHub (0 nos cards fixos de fallback).
  final int stars;
}
