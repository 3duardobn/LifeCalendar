# AGENTS.md — Calendar of Your Life

App Flutter Android inspirado no pôster "Calendar of Your Life" da Kurzgesagt:
uma grade de **5.200 semanas** (100 anos × 52) que se preenche automaticamente
a partir da data de nascimento.

## Ambiente

- **Flutter SDK**: `~/sdk/flutter/bin/flutter` (versão 3.41.9, stable).
  Adicione ao PATH com:
  ```bash
  export PATH="$HOME/sdk/flutter/bin:$PATH"
  ```
- **Android SDK**: `ANDROID_HOME=/home/eduardo/.local/share/android/Sdk`
  (o SDK fica em `~/.local/share/android/Sdk`; há um espelho em
  `~/Android/Sdk`, usado pelo VenceHoje).
- **Java**: usar **17** para builds Android (`export JAVA_HOME=/usr/lib/jvm/java-17-openjdk`),
  porque o Java 26 causa problemas com o Gradle/AGP desta versão.

## Comandos de verificação

```bash
flutter analyze   # lint estático — deve passar sem warnings
flutter test      # testes de unidade da lógica de cálculo
flutter build apk --release   # gera build/app/outputs/flutter-apk/app-release.apk
```

## Convenções do projeto

- **Sem comentários no código** (a menos que o usuário peça).
- Seguir a arquitetura por camadas já usada nos outros apps Flutter do usuário
  (`~/projetos/flutter/VenceHoje`): `core/`, `domain/`, `data/`, `presentation/`.
- **Lógica de cálculo é pura e testável** — fica em `domain/life_calculator.dart`,
  sem dependências de Flutter, coberta por testes em `test/`.
- Tema claro = fundo branco com pontos pretos (igual pôster original B&W);
  tema escuro = fundo preto com pontos brancos. Toggle na tela principal.
- Estado: a data de nascimento é persistida com `shared_preferences`
  (`data/datasources/birth_date_datasource.dart`).

## Regras do modelo de vida

- Expectativa de vida: **100 anos = 5.200 semanas** (igual ao original).
- 52 colunas (semanas do ano) × 100 linhas (anos de vida).
- `weeksLived = (hoje - nascimento).inDays ~/ 7`.
- `currentWeekIndex = weeksLived + 1`; `row = (currentWeekIndex - 1) ~/ 52`;
  `weekOfYear = (currentWeekIndex - 1) % 52 + 1`.
- Semana atual destacada (anel); semanas vividas preenchidas; futuras em contorno.

## Regras globais

- **Nunca deletar arquivos** — mostrar o caminho ao usuário e deixar que ele remova.