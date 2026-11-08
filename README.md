# Life Calendar

<p align="center">
  <a href="https://0rwx.com"><img src="https://img.shields.io/badge/0rwx-x%20%7C%20execute-critical?style=flat-square" alt="0rwx: x (Execute)" /></a>
</p>

<p align="center">
  <img src="assets/store/feature_graphic.png" alt="Life Calendar" width="480" />
</p>

Visualize sua vida em semanas: cada quadrado é uma semana. 100 anos, 5.200 semanas.

A cada semana vivida, um quadrado é preenchido. O quadrado atual é destacado com um
anel. Toque e arraste para navegar, e use o zoom para explorar o pôster completo.

## Baixar

- **Web**: https://3duardobn.github.io/LifeCalendar/
- **APK / AAB**: [Releases](https://github.com/3duardobn/LifeCalendar/releases)
- **F-Droid**: em processo de submissão
- **Google Play**: em breve

## Funcionalidades

- Grade de 5.200 semanas (100 anos × 52 semanas).
- Colunas são as semanas do ano; linhas são os anos de vida.
- Preenchimento automático a partir da data de nascimento.
- Painel de estatísticas: semana do ano, fileira (ano), semanas vividas, semanas
  restantes, porcentagem de semanas vividas e data de nascimento.
- Zoom e navegação livres pelo pôster.
- Tema claro (fundo branco, pontos pretos) e escuro (fundo preto, pontos brancos).
- Suporte a idiomas: português, inglês e espanhol. Segue o idioma do aparelho,
  com inglês como padrão quando o idioma não é suportado.
- **Sem anúncios, sem rastreamento, sem coleta de dados** — funciona 100% offline.
  Consulte a [Política de Privacidade](https://edbn.dev/lifecalendar/privacy).

## Captura de tela

*Em breve.*

## Requisitos

- Flutter SDK 3.x (testado com 3.41.7 stable)
- Android SDK para build de APK
- Navegador (Chrome) para rodar/buildar a versão web

## Como executar

```bash
flutter pub get
flutter run            # Android
flutter run -d chrome  # Web
```

## Build de release

Android:

```bash
flutter build apk --release
flutter build appbundle --release
```

Artefatos em `build/app/outputs/flutter-apk/app-release.apk` e
`build/app/outputs/bundle/release/app-release.aab`.

Web (GitHub Pages, URL de projeto `/LifeCalendar/`):

```bash
flutter build web --release --base-href="/LifeCalendar/"
```

Saída em `build/web/`. O deploy para o GitHub Pages é automático no push da
`main` via `.github/workflows/deploy-web.yml`.

## Testes

```bash
flutter analyze
flutter test
```

## Estrutura do projeto

```
lib/
├── app/            # Widget raiz e navegação
├── core/           # Tema e utilitários
├── data/           # Persistência (SharedPreferences)
├── domain/         # Lógica de cálculo pura e testável
└── presentation/   # Telas (onboarding, pôster, configurações)
test/               # Testes de unidade e widget
```

A lógica de cálculo fica em `lib/domain/life_calculator.dart`, sem dependências de
Flutter, coberta por testes em `test/`.

## Transparência de IA (0rwx: x)

Este projeto adota a classificação do **[Framework 0rwx](https://0rwx.com/)** no nível **x (Execute / "I curate")**.

O desenvolvimento adota fluxo *vibe coding* e sistemas agênticos autônomos de IA (Claude, Gemini, Jules, Antigravity). O mantenedor humano atua na concepção de requisitos, curadoria e validação rigorosa do comportamento no app e na web. Para detalhes completos das diretrizes e contribuições, veja [0rwx.md](0rwx.md).

## Licença

Este projeto é licenciado sob a **GNU General Public License v2.0** (GPL-2.0), a
mesma licença usada pelo kernel Linux. Consulte o arquivo [LICENSE](LICENSE).
