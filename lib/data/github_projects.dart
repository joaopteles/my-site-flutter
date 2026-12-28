import 'dart:convert';

import 'package:http/http.dart' as http;

import 'profile_data.dart';

/// Busca os repositórios públicos mais recentes do João na API pública
/// do GitHub (sem token) para alimentar a seção Projetos.
///
/// Retorna `null` em qualquer falha (sem rede, rate limit, timeout,
/// resposta inesperada) — quem chama mantém os cards fixos de
/// [ProfileData.projects] como fallback, sem quebrar a página.
Future<List<Project>?> fetchGitHubProjects({int limit = 6}) async {
  try {
    final Uri uri = Uri.https(
      'api.github.com',
      '/users/joaopteles/repos',
      <String, String>{'sort': 'updated', 'per_page': '30'},
    );
    final http.Response response = await http.get(
      uri,
      headers: const <String, String>{
        'Accept': 'application/vnd.github+json',
      },
    ).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      return null;
    }
    final Object? decoded = jsonDecode(response.body);
    if (decoded is! List) {
      return null;
    }

    final List<Project> projects = <Project>[];
    for (final Object? item in decoded) {
      if (projects.length >= limit) {
        break;
      }
      if (item is! Map) {
        continue;
      }
      // Fora forks e o repositório de perfil (mesmo nome do usuário).
      if (item['fork'] == true || item['name'] == 'joaopteles') {
        continue;
      }
      final Object? name = item['name'];
      final Object? htmlUrl = item['html_url'];
      if (name is! String || name.isEmpty || htmlUrl is! String) {
        continue;
      }
      final Object? description = item['description'];
      final Object? language = item['language'];
      final Object? stars = item['stargazers_count'];
      projects.add(
        Project(
          title: name,
          description: description is String && description.trim().isNotEmpty
              ? description.trim()
              : 'Repositório público no GitHub.',
          url: htmlUrl,
          tag: language is String && language.isNotEmpty ? language : 'GitHub',
          stars: stars is int ? stars : 0,
        ),
      );
    }
    return projects.isEmpty ? null : projects;
  } catch (_) {
    // Sem rede, timeout ou JSON inesperado: fallback silencioso.
    return null;
  }
}
