# Calendar of Your Life — Plano de Implementação

App Flutter inspirado no pôster **"Calendar of Your Life"** da Kurzgesagt
(<https://shop-us.kurzgesagt.org/products/lifespan-calendar-poster>). O pôster
mostra a vida inteira como uma grade de **5.200 pontos** — **100 anos × 52
semanas** — onde cada ponto é uma semana de vida. A pessoa marca manualmente as
semanas que já viveu.

Este app faz isso **automaticamente**: o usuário informa a data de nascimento e o
app preenche as semanas vividas, destaca a semana atual e mostra o status
(semana atual do ano, em qual fileira/ano está, semanas vividas, semanas
restantes e % da vida).

## 1. Objetivo

- Entrada: data de nascimento (persistida localmente via `shared_preferences`).
- Cálculo automático das semanas vividas a partir de hoje.
- Grade interativa 52 colunas (semanas) × 100 linhas (anos), com pan e zoom.
- Painel de status com os principais indicadores.
- Tema claro (branco, igual ao pôster original B&W) e tema escuro (preto).

## 2. Decisões e especificações

### Grade e unidades

| Item                    | Valor                                   |
|-------------------------|-----------------------------------------|
| Expectativa de vida     | 100 anos (igual ao pôster original)     |
| Semanas por ano         | 52                                      |
| Total de semanas        | 5.200                                   |
| Colunas (eixo X)        | 52 = semanas do ano ("Weeks of Life")   |
| Linhas (eixo Y)         | 100 = anos de vida ("Years of Life")    |

### Cálculo (módulo `life_calculator`)

- `weeksLived = (hoje - nascimento).inDays ~/ 7` — semanas completas vividas.
- `currentWeekIndex = weeksLived + 1` — índice (1-based) da semana atual no grid.
- `row (ano) = (currentWeekIndex - 1) ~/ 52` (0-based) → ano de vida.
- `column (semana do ano) = (currentWeekIndex - 1) % 52` (0-based).
- `weekOfYear = column + 1` — a semana atual do ano (status mostrado ao usuário).
- `weeksRemaining = totalWeeks - weeksLived`.
- `percentLived = weeksLived / totalWeeks`.

### Fases da vida (eixo direito, cores do pôster Kurzgesagt)

| Fase              | Anos  | Cor        |
|-------------------|-------|------------|
| Childhood         | 0–12  | `#ECCBAA`  |
| Adolescence       | 13–19 | `#F0B7B6`  |
| Early Adulthood   | 20–34 | `#E69DC8`  |
| Middle Adulthood  | 35–49 | `#F693DD`  |
| Mature Adulthood  | 50–79 | `#76D7F6`  |
| Late Adulthood    | 80–100| `#74E085`  |

Em modo claro (B&W), todas as semanas vividas são pintadas de preto; em modo
escuro, de branco. A semana atual recebe destaque (anel/contorno). As fases
podem ser usadas como cores opcionais.

### Estilo visual

- Modo claro: fundo branco, pontos vividos pretos, futuro em contorno cinza.
- Modo escuro: fundo preto, pontos vividos brancos, futuro em contorno cinza.
- Toggle de tema no topo da tela principal.

## 3. Estrutura do projeto

```
lib/
├── main.dart                     # bootstrap, carrega data salva e roda o app
├── app/
│   └── app.dart                  # MaterialApp, temas, rota inicial
├── core/
│   ├── constants/
│   │   └── life_stages.dart      # fases da vida + cores
│   └── theme/
│       └── app_theme.dart        # temas claro/escuro (estilo Kurzgesagt)
├── domain/
│   ├── models/
│   │   └── life_stats.dart       # modelo com todos os indicadores calculados
│   └── life_calculator.dart      # lógica pura de cálculo (testável)
├── data/
│   └── datasources/
│       └── birth_date_datasource.dart  # persistência da data via SharedPreferences
└── presentation/
    ├── onboarding/
    │   └── onboarding_screen.dart      # seletor de data de nascimento
    ├── poster/
    │   ├── poster_screen.dart          # tela principal com o pôster + status
    │   └── poster_painter.dart         # CustomPainter da grade 52×100
    └── widgets/
        └── status_panel.dart           # painel de status (rodapé)
```

## 4. Passos de execução

1. **Instalar Flutter SDK 3.41.9** (mesma versão usada com sucesso no projeto
   `VenceHoje` desta máquina, para compatibilidade com Gradle/Java).
   - Path: `~/sdk/flutter_linux_3.41.9-stable/flutter`.
2. **Criar o projeto** com `flutter create` (plataforma `android`).
3. **Adicionar dependência** `shared_preferences` para persistir a data.
4. **Implementar a lógica pura** (`life_calculator`) e cobrir com testes de
   unidade.
5. **Implementar a UI**: onboarding (date picker) → pôster (CustomPainter +
   InteractiveViewer) → painel de status.
6. **Validar**: `flutter analyze` e `flutter test`.
7. **Build**: `flutter build apk --release` com `JAVA_HOME` apontando para Java 17.

## 5. Como rodar

```bash
export PATH="$HOME/sdk/flutter/bin:$PATH"
flutter analyze
flutter test
flutter build apk --release
```

APK gerado em `build/app/outputs/flutter-apk/app-release.apk`.

## 6. Ambiente (levantado no início)

| Componente          | Status                                            |
|---------------------|---------------------------------------------------|
| Pasta de trabalho   | `~/projetos/vibe_code/calendar_of_lifer` (vazia)  |
| Flutter SDK         | Não instalado → baixado 3.41.9 em `~/sdk`         |
| Dart                | 3.13.0 em `/usr/bin/dart` (independe do SDK)      |
| Android SDK         | `ANDROID_HOME=/home/eduardo/.local/share/android` |
| Java                | 17 e 26 disponíveis → usar **17** para o build    |
| AVD disponível      | `Pixel_9a` (não usado; entrega é APK)             |