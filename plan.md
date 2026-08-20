# Life Calendar — Plano de Implementação

App Flutter Android "Life Calendar": uma grade de **5.200 semanas** (100 anos ×
52) que se preenche automaticamente a partir da data de nascimento. Cada ponto
é uma semana de vida.

O app faz isso **automaticamente**: o usuário informa a data de nascimento e o
app preenche as semanas vividas, destaca a semana atual e mostra o status
(semana atual do ano, em qual fileira/ano está, semanas vividas, semanas
restantes e % da vida).

> Status atual: **implementado e publicado no GitHub** (branch `main`). Este
> documento registra as decisões de design. Pendências em `TODO.md`.

## 1. Objetivo

- Entrada: data de nascimento (persistida localmente via `shared_preferences`).
- Cálculo automático das semanas vividas a partir de hoje.
- Grade interativa 52 colunas (semanas) × 100 linhas (anos), com pan e zoom.
- Painel de status com os principais indicadores (gaveta deslizante).
- Tema claro (fundo branco, pontos pretos) e tema escuro (fundo preto, pontos
  brancos).
- i18n: pt-BR, en, es (idioma segue o aparelho ou é escolhido nas Configurações).

## 2. Decisões e especificações

### Grade e unidades

| Item                    | Valor                                   |
|-------------------------|-----------------------------------------|
| Expectativa de vida     | 100 anos                                |
| Semanas por ano         | 52                                      |
| Total de semanas        | 5.200                                   |
| Colunas (eixo X)        | 52 = semanas do ano                     |
| Linhas (eixo Y)         | 100 = anos de vida                      |

### Cálculo (módulo `life_calculator`)

- `weeksLived = (hoje - nascimento).inDays ~/ 7` — semanas completas vividas.
- `currentWeekIndex = weeksLived + 1` — índice (1-based) da semana atual no grid.
- `row (ano) = (currentWeekIndex - 1) ~/ 52` (0-based) → ano de vida.
- `column (semana do ano) = (currentWeekIndex - 1) % 52` (0-based).
- `weekOfYear = column + 1` — a semana atual do ano (status mostrado ao usuário).
- `weeksRemaining = totalWeeks - weeksLived`.
- `percentLived = weeksLived / totalWeeks`.

### Estilo visual

- Modo claro: fundo branco, pontos vividos pretos, futuro em contorno cinza.
- Modo escuro: fundo preto, pontos vividos brancos, futuro em contorno cinza.
- Semana atual destacada com anel/contorno.
- Toggle de tema: ícone na barra do pôster (não fica nas Configurações).

### Ícone do app

- Gerado por `tool/gen_icon.py` (Python/PIL): fundo branco + grade de pontos
  escuros (o formato do pôster), com adaptive icon para Android 8+.
- Regenerar: `python3 tool/gen_icon.py && dart run flutter_launcher_icons`.

## 3. Estrutura do projeto

```
lib/
├── main.dart                     # bootstrap, carrega data salva e roda o app
├── app/
│   └── app.dart                  # MaterialApp, temas, locale, GlobalKey<NavigatorState>
├── core/
│   ├── constants/
│   │   └── life_stages.dart      # fases da vida + cores
│   ├── theme/
│   │   └── app_theme.dart        # temas claro/escuro
│   └── utils/
│       └── date_formatter.dart   # data formatada por locale (DateFormat.yMd)
├── domain/
│   ├── models/
│   │   └── life_stats.dart       # modelo com todos os indicadores calculados
│   └── life_calculator.dart      # lógica pura de cálculo (testável)
├── data/
│   └── datasources/
│       └── birth_date_datasource.dart  # persistência: birth_date, is_dark, locale
├── l10n/
│   ├── app_en.arb                # inglês (fallback padrão)
│   ├── app_pt.arb                # português
│   └── app_es.arb                # espanhol
└── presentation/
    ├── onboarding/
    │   └── onboarding_screen.dart      # seletor de data de nascimento
    ├── poster/
    │   ├── poster_screen.dart          # pôster + gaveta de stats + AppBar
    │   └── poster_painter.dart         # CustomPainter da grade 52×100
    ├── settings/
    │   └── settings_screen.dart        # data de nascimento + idioma
    └── widgets/
        └── status_panel.dart           # gaveta deslizante (DraggableScrollableSheet)
```

## 4. Build e publicação

- Build local completo: `./build.sh` (analyze + test + APK + AAB).
- CI: `.github/workflows/build.yml` — analyze + test + APK + AAB assinados,
  cria release no GitHub no push de tag `v*` (nome "Life Calendar <tag>").
- Assinatura: usa keystore real se os secrets existirem (`KEYSTORE_BASE64`,
  `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`), senão a debug key.
  Verificação do APK com `apksigner verify --print-certs`.
- Publicar release: `git tag v1.0.0 && git push origin v1.0.0`.

## 5. Como rodar

```bash
export PATH="/home/eduardo/projetos/bin/flutter/flutter/bin:$PATH"
export ANDROID_HOME=/home/eduardo/Android/Sdk
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
flutter analyze
flutter test
flutter build apk --release
```

APK gerado em `build/app/outputs/flutter-apk/app-release.apk`.

## 6. Ambiente

| Componente          | Status                                            |
|---------------------|---------------------------------------------------|
| Pasta de trabalho   | `~/projetos/personal/LifeCalendar`                |
| Flutter SDK         | 3.41.7 stable em `/home/eduardo/projetos/bin/flutter/flutter` |
| Android SDK         | `ANDROID_HOME=/home/eduardo/Android/Sdk`          |
| Java                | usar **17** para o build (`/usr/lib/jvm/java-17-openjdk-amd64`) |
| Repo remoto         | `git@github.com:3duardobn/LifeCalendar.git` (main)|