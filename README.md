# Site pessoal do João Pedro Teles — Flutter

Protótipo do site pessoal refeito em **Flutter**: o mesmo código roda
na web (publicável no GitHub Pages) e gera o **app Android**.

🌐 **Site publicado:** https://joaopteles.github.io/my-site-flutter/

## 📱 Baixar o APK (Android)

[![Baixar APK](https://img.shields.io/badge/⬇_Baixar_o_APK_mais_recente-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/joaopteles/my-site-flutter/releases/download/apk-latest/app-debug.apk)

O APK é gerado automaticamente a cada publicação na `main` e fica na
release [APK mais recente](https://github.com/joaopteles/my-site-flutter/releases/tag/apk-latest).
É a versão debug: ao instalar, o Android pode pedir permissão para
instalar de fontes desconhecidas.

Tema escuro elegante, responsivo, com fundo aurora animado e parallax
ao mouse, tipografia cinética com palavra rotativa, botões magnéticos,
cards com tilt 3D + spotlight, reveals no scroll (blur/fade/slide),
bento grid, contadores animados, marquee de skills, barra de progresso
de scroll e nav glassmorphism. Sem dependências externas além do SDK
do Flutter.

## Estrutura

```
lib/
  main.dart                  # entrada
  app.dart                   # MaterialApp
  theme/app_theme.dart       # cores e tema
  data/profile_data.dart     # todo o conteúdo (edite aqui)
  pages/home_page.dart       # hero, sobre, experiência, projetos, contato
  widgets/                   # fundo animado, mockup, cards, marquee etc.
  utils/open_link*.dart      # abrir links sem url_launcher
web/                         # index.html, manifest e ícones
android/                     # projeto Android (gerado pelo flutter create)
.github/workflows/
  deploy-pages.yml           # build web + deploy no GitHub Pages
  build-android.yml          # build APK debug como artefato
```

Para trocar textos, skills, experiência ou projetos, edite só
`lib/data/profile_data.dart`.

## Rodar localmente

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install)
instalado (`flutter doctor` sem erros para web/Android).

```bash
flutter pub get
flutter run -d chrome        # web
flutter run                  # Android (emulador ou aparelho)
flutter analyze
flutter test
```

## Publicar no GitHub Pages

O workflow `.github/workflows/deploy-pages.yml` já builda com o
`--base-href` correto a partir do nome do repositório e publica via
GitHub Actions. Falta só criar o repositório e ativar o Pages:

1. Crie o repositório (ex.: `joaopteles/my-site-flutter`) no GitHub,
   **sem** README/licença iniciais.
2. Envie este código:

   ```bash
   cd my-site-flutter
   git init
   git add .
   git commit -m "feat: site pessoal em Flutter"
   git branch -M main
   git remote add origin https://github.com/joaopteles/my-site-flutter.git
   git push -u origin main
   ```

3. No GitHub: **Settings → Pages → Build and deployment → Source:
   GitHub Actions**.
4. O push na `main` dispara o workflow; ao terminar, o site fica em
   `https://joaopteles.github.io/my-site-flutter/`.

> Para substituir o site atual, use o repositório `joaopteles/my-site`
> no lugar: o `base-href` se ajusta sozinho e a URL continua
> `https://joaopteles.github.io/my-site/`. Nesse caso, considere
> guardar o código React antigo numa branch antes de substituir.

## Gerar o app Android

Local:

```bash
flutter build apk --debug     # APK instalável direto
flutter build apk --release   # precisa de assinatura (keystore)
```

Pelo GitHub: o workflow `.github/workflows/build-android.yml` roda a
cada push na `main` (ou manualmente em **Actions → Build APK Android →
Run workflow**) e deixa o `app-debug.apk` como artefato para baixar.

Para publicar na Play Store depois: gerar um keystore, configurar
`android/key.properties` + signing no `android/app/build.gradle(.kts)`
e buildar `flutter build appbundle --release`.

## Observações

- Links externos abrem em nova aba na web; no app, mostram diálogo
  para copiar o link (sem `url_launcher`, para manter zero
  dependências). Se quiser abrir o navegador do aparelho, adicione
  `url_launcher` ao `pubspec.yaml` e troque `lib/utils/open_link.dart`.
- Nenhum dado pessoal sensível no código: só nome, cargo, cidade,
  LinkedIn e GitHub públicos.
