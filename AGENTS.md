# AGENTS.md — Life Calendar

App Flutter Android "Life Calendar" (também chamado "Calendar of Your Life" no
início): uma grade de **5.200 semanas** (100 anos × 52) que se preenche
automaticamente a partir da data de nascimento. Nome de exibição: **Life
Calendar** (removida toda referência ao pôster da Kurzgesagt).

## Ambiente

- **Flutter SDK**: `~/sdk/flutter/bin/flutter` (versão 3.41.9, stable).
  Adicione ao PATH com:
  ```bash
  export PATH="$HOME/sdk/flutter/bin:$PATH"
  ```
- **Android SDK**: `ANDROID_HOME=/home/eduardo/.local/share/android/Sdk`
  (o SDK fica em `~/.local/share/android/Sdk`; há um espelho em
  `~/Android/Sdk`, usado pelo VenceHoje; em `/home/eduardo/.local/share/android/Sdk`).
- **Java**: usar **17** para builds Android (`export JAVA_HOME=/usr/lib/jvm/java-17-openjdk`),
  porque o Java 26 causa problemas com o Gradle/AGP desta versão.

## Comandos de verificação

```bash
flutter analyze   # lint estático — deve passar sem warnings
flutter test      # testes de unidade da lógica de cálculo
flutter build apk --release   # gera build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release  # gera build/app/outputs/bundle/release/app-release.aab
```

## Build e CI/CD

- **`build.sh`** (raiz): build completo local — analyze + test + APK + AAB.
  Exporta as variáveis de ambiente de Flutter/Android/Java automaticamente.
- **`.github/workflows/build.yml`**: dispara no push de tag `v*` ou manual
  (`workflow_dispatch`). Roda analyze + test, constrói APK e AAB, **cria release
  no GitHub** (nome "Life Calendar <tag>") com os dois artefatos e verifica a
  assinatura do APK com `apksigner`.
- **Assinatura no CI**: se os secrets do repo existirem, o Gradle assina com o
  keystore real; senão usa a debug key. Secrets usados no workflow:
  `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`.
  O `build.gradle.kts` lê as env vars `KEYSTORE_PATH`, `KEYSTORE_PASSWORD`,
  `KEY_ALIAS`, `KEY_PASSWORD` e só configura a assinatura de release se todas
  estiverem presentes.
- **Identidade Android**: applicationId/namespace = `dev.edbn.lifecalendar`
  (package antigo `com.eduardobn.calendar_of_lifer` foi movido para a lixeira
  com `trash-put`). `MainActivity` em
  `android/app/src/main/kotlin/dev/edbn/lifecalendar/`.
- **Ícone do app**: gerado por `tool/gen_icon.py` (Python/PIL) — fundo branco +
  grade de pontos escuros. Regenerar com:
  ```bash
  python3 tool/gen_icon.py && dart run flutter_launcher_icons
  ```
  Config em `pubspec.yaml` (`flutter_launcher_icons`). Adaptive icon usa fundo
  branco. Ícones em `assets/icon/icon.png` e `icon_foreground.png`.

## Git e repo remoto

- Repo Git criado, remote: `git@github.com:3duardobn/LifeCalendar.git`, branch `main`.
- Para publicar release: `git tag v1.0.0 && git push origin v1.0.0`.
- Pendências e plano de implementação ficam em **`TODO.md`** e **`plan.md`** (não
  no AGENTS.md).

## Convenções do projeto

- **Sem comentários no código** (a menos que o usuário peça).
- Seguir a arquitetura por camadas já usada nos outros apps Flutter do usuário
  (`~/projetos/flutter/VenceHoje`): `core/`, `domain/`, `data/`, `presentation/`.
- **Lógica de cálculo é pura e testável** — fica em `domain/life_calculator.dart`,
  sem dependências de Flutter, coberta por testes em `test/`.
- Tema claro = fundo branco com pontos pretos; tema escuro = fundo preto com
  pontos brancos. Toggle na tela principal e nas configurações (tema foi movido
  para fora das Configurações — só o ícone na barra do pôster).
- Estado: data de nascimento, tema e idioma são persistidos com
  `shared_preferences` (`data/datasources/birth_date_datasource.dart`).

## i18n

- Idiomas: **pt-BR**, **en**, **es** (ARBs em `lib/l10n/app_en.arb`,
  `app_pt.arb`, `app_es.arb`; `l10n.yaml` com `nullable-getter: false`).
- Regenerar com `flutter gen-l10n`.
- O app segue o idioma do aparelho por padrão; se o idioma não estiver na lista,
  cai para **inglês** (primeiro em `supportedLocales`).
- Idioma configurável em Configurações (Padrão do sistema / Português / English /
  Español). Persistido na chave `locale`.
- **Data formatada por locale**: `core/utils/date_formatter.dart` usa
  `DateFormat.yMd(languageCode)` — dd/mm/yyyy em pt/es, mm/dd/yyyy em en.

## Telas e navegação

- `presentation/onboarding/onboarding_screen.dart`: escolhe data de nascimento
  (botões de tema e configurações no topo).
- `presentation/poster/poster_screen.dart`: pôster + painel de estatísticas.
  AppBar: título (com `FittedBox`, encolhe conforme o idioma) + ícone de tema +
  engrenagem que abre Configurações direto.
- `presentation/settings/settings_screen.dart`: alterar data de nascimento e
  idioma (tema NÃO fica mais aqui).
- `presentation/widgets/status_panel.dart`: painel de stats em **gaveta
  deslizante** (`DraggableScrollableSheet`), começa recolhida (12% da tela,
  `minChildSize`/`initialChildSize` 0.12, `maxChildSize` 0.56, snap). A gaveta
  fica acima da zona de gestos do Android (padding `MediaQuery.paddingOf.bottom`).
  Cards com `IntrinsicHeight` + `FittedBox` (texto sem quebra, escala a fonte).
  O pôster ocupa só a área acima da gaveta — `PosterScreen` acompanha a altura
  via `DraggableScrollableNotification` (não existe `onExtentChanged` nesta
  versão do Flutter).
- Navegação: `app.dart` usa `GlobalKey<NavigatorState>` no `MaterialApp` (o
  `context` do state fica ACIMA do MaterialApp, então `Navigator.of(context)` lá
  não funciona).

## Pôster e zoom

- `InteractiveViewer` com `constrained: false` (se for `constrained: true`,
  corta a última fileira do pôster) e `minScale: 0.1, maxScale: 50`.
- Colunas = semanas, linhas = anos (`row = weekIndex ~/ 52`,
  `column = weekIndex % 52`).

## Regras do modelo de vida

- Expectativa de vida: **100 anos = 5.200 semanas**.
- 52 colunas (semanas do ano) × 100 linhas (anos de vida).
- `weeksLived = (hoje - nascimento).inDays ~/ 7`.
- `currentWeekIndex = weeksLived + 1`; `row = (currentWeekIndex - 1) ~/ 52`;
  `weekOfYear = (currentWeekIndex - 1) % 52 + 1`.
- Semana atual destacada (anel); semanas vividas preenchidas; futuras em contorno.
- `PosterScreen` recalcula stats em `didUpdateWidget` quando `birthDate` muda
  (sem isso, trocar a data não re-renderiza até reabrir o app).

## Regras globais

- **Nunca deletar arquivos** — mostrar o caminho ao usuário e deixar que ele
  remova. Alternativa autorizada pelo usuário: **`trash-put`** (já usado para o
  `MainActivity.kt` antigo).